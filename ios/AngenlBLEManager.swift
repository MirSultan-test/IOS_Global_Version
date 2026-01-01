//
//  AngenlBLEManager.swift
//  Runner
//
//  Created by angenl on 2025-10-02.
//
import CoreBluetooth

class AngenlBLEManager: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    
    private var centralManager: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var writeCharacteristic: CBCharacteristic?
    
    private var dataToSend: Data = Data()
    private var sendOffset = 0
    private var mtu: Int = 179 // 默认 ATT_MTU 23，iOS最大可用数据是MTU-3
    private var sendQueue: [Data] = []
    private var isSending = false
    private var totalBytesSent: Int = 0
    private var speedTimer: Timer?
    private var sendStartTime: Date?
    
    private var targetName: String
    var isReadyToSend = false
    var onConnected: (() -> Void)?  // 新增连接成功回调
    var onReadyToSend: (() -> Void)? // 新增回调，连接 + 可写特征准备好时触发
    var onDisconnected: (() -> Void)?
    var onFailed: ((Error?) -> Void)?
    var onAllDataSent: (() -> Void)?
    
    // MARK: - 初始化
    init(targetName: String) {
        self.targetName = targetName
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }
    
    // MARK: - 扫描 & 连接
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            centralManager.scanForPeripherals(withServices: nil, options: nil)
        } else {
            print("BLE not available")
        }
    }
    
    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {
        if let name = peripheral.name, name.contains(targetName) {//name == targetName
            print("发现目标设备: \(name)")
            self.peripheral = peripheral
            self.peripheral?.delegate = self
            centralManager.stopScan()
            centralManager.connect(peripheral, options: nil)
        }
    }
    
    func centralManager(_ central: CBCentralManager,
                        didConnect peripheral: CBPeripheral) {
        print("已连接设备: \(peripheral.name ?? "Unknown")")
        peripheral.discoverServices(nil)
        onConnected?()
    }
    
    // MARK: - 发现服务 & 特征
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        for service in services {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        guard let characteristics = service.characteristics else { return }
        for characteristic in characteristics {
            
            if(characteristic.uuid.uuidString == "49535343-8841-43F4-A8D4-ECBE34729BB3") {
                writeCharacteristic = characteristic
                
                onReadyToSend?()
                self.isReadyToSend = true
                break
            }
            
            
//            if characteristic.properties.contains(.write) || characteristic.properties.contains(.writeWithoutResponse) {
//                writeCharacteristic = characteristic
//                print("找到可写特征")
//            }
        }
    }
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        print("🔌 BLE 已断开: \(error?.localizedDescription ?? "无错误")")
        self.isReadyToSend = false
        onDisconnected?()
    }
    // 连接失败
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        print("❌ BLE 连接失败: \(error?.localizedDescription ?? "未知错误")")
        self.isReadyToSend = false
        onFailed?(error)
    }
    func startScanAndConnect() {
            print("🔍 开始扫描设备: \(targetName)")
            centralManager.scanForPeripherals(withServices: nil, options: nil)
    }
    func disconnect() {
        if let peripheral = peripheral {
            centralManager.cancelPeripheralConnection(peripheral)
            print("🔌 已手动断开 BLE 连接")
        }
        self.peripheral = nil
        self.writeCharacteristic = nil
        self.isReadyToSend = false
        self.isSending = false
        self.sendQueue.removeAll() // ✅ 清空未发送的数据
        self.sendQueue = []
        
    }

    // MARK: - 发送数据
    func sendData(_ data: Data) {
//        guard let peripheral = peripheral, let characteristic = writeCharacteristic else {
//            print("未连接或未找到可写特征，稍后再试")
//            return
//        }
//        self.dataToSend = data
//        self.sendOffset = 0
//        self.mtu = peripheral.maximumWriteValueLength(for: .withResponse)
//        sendNextChunk(peripheral: peripheral, characteristic: characteristic)
        sendQueue.append(data)
        processNextInQueue()
    }
    private func processNextInQueue() {
        guard !sendQueue.isEmpty else {
                print("🎉 所有数据发送完成")
                isSending = false
                stopSpeedMeasurement()//停止测速
                onAllDataSent?()   // ✅ 在真正全部发完时触发
                return
            }
        // 如果还在发送，就不启动新的任务
        guard !isSending else { return }
        isSending = true
        dataToSend = sendQueue.removeFirst()
        sendOffset = 0

        guard let peripheral = peripheral, let characteristic = writeCharacteristic else {
            print("未连接或未找到可写特征，稍后再试")
            isSending = false
            return
        }

        //mtu = peripheral.maximumWriteValueLength(for: .withResponse)
        sendNextChunk(peripheral: peripheral, characteristic: characteristic)
    }
    private func sendNextChunk(peripheral: CBPeripheral, characteristic: CBCharacteristic) {
        guard sendOffset < dataToSend.count else {
//            print("数据发送完成")
//            return
            print("✅ 一条数据发送完成")
            isSending = false
            processNextInQueue() // 自动发送下一个
            return
        }
        if sendStartTime == nil { startSpeedMeasurement() }//测速
        
        let end = min(sendOffset + mtu, dataToSend.count)
        let chunk = dataToSend.subdata(in: sendOffset..<end)
        totalBytesSent += chunk.count
        peripheral.writeValue(chunk, for: characteristic, type: .withResponse)
    }
    
    // MARK: - 写入回调
    func peripheral(_ peripheral: CBPeripheral,
                    didWriteValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        if let err = error {
            print("写入失败: \(err.localizedDescription)")
            return
        }
        sendOffset += mtu
        sendNextChunk(peripheral: peripheral, characteristic: characteristic)
    }
    
    // MARK: - 可选：应用层 ACK
    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        // 下位机业务层 ACK 可在这里处理
    }
    
    // 启动测速
    private func startSpeedMeasurement() {
        sendStartTime = Date()
        totalBytesSent = 0
        
        // 每秒计算一次速率
        speedTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let start = self.sendStartTime else { return }
            let duration = Date().timeIntervalSince(start)
            let kbps = Double(self.totalBytesSent) / duration / 1024.0
            print(String(format: "📶 当前平均速率: %.2f KB/s", kbps))
        }
    }

    // 停止测速
    private func stopSpeedMeasurement() {
        speedTimer?.invalidate()
        speedTimer = nil
        self.sendStartTime = nil
    }
}


