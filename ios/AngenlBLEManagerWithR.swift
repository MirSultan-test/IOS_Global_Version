//
//  AngenlBLEManagerWithR.swift
//  Runner
//
//  Created by angenl on 2025-10-06.
//

//import CoreBluetooth
//import Foundation
//
//class AngenlBLEManagerWithR: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
//    private var centralManager: CBCentralManager!
//    private var targetPeripheral: CBPeripheral?
//    private var targetCharacteristic: CBCharacteristic?
//    private var targetName: String
//
//    private var sendQueue = [Data]()           // 待发送数据队列
//    private var isReadyToSend = true           // 系统缓冲区是否可写
//    private let mtuLimit = 182                 // iOS 最大 payload
//    var isReadyToConnect = false
//    var onReadyToSend: (() -> Void)? // 新增回调，连接 + 可写特征准备好时触发
//    // MARK: - 初始化：传入目标蓝牙设备名
//    init(targetName: String) {
//        self.targetName = targetName
//        super.init()
//        self.centralManager = CBCentralManager(delegate: self, queue: .main)
//    }
//
//    // MARK: - 扫描并连接
//    func centralManagerDidUpdateState(_ central: CBCentralManager) {
//        if central.state == .poweredOn {
//            print("✅ 蓝牙已开启，开始扫描设备：\(targetName)")
//            central.scanForPeripherals(withServices: nil, options: nil)
//        } else {
//            print("⚠️ 蓝牙未开启或不可用，当前状态：\(central.state.rawValue)")
//        }
//    }
//
//    func centralManager(_ central: CBCentralManager,
//                        didDiscover peripheral: CBPeripheral,
//                        advertisementData: [String : Any],
//                        rssi RSSI: NSNumber) {
//        if let name = peripheral.name, name.contains(targetName) {
//            print("🎯 找到目标设备：\(name)，开始连接...")
//            targetPeripheral = peripheral
//            targetPeripheral?.delegate = self
//            central.stopScan()
//            central.connect(peripheral, options: nil)
//        }
//    }
//
//    func centralManager(_ central: CBCentralManager,
//                        didConnect peripheral: CBPeripheral) {
//        print("✅ 已连接 \(peripheral.name ?? "未知设备")，发现服务中...")
//        peripheral.discoverServices(nil)
//    }
//
//    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
//        for service in peripheral.services ?? [] {
//            print("🔍 发现服务：\(service.uuid)")
//            peripheral.discoverCharacteristics(nil, for: service)
//        }
//    }
//
//    func peripheral(_ peripheral: CBPeripheral,
//                    didDiscoverCharacteristicsFor service: CBService,
//                    error: Error?) {
//        for characteristic in service.characteristics ?? [] {
//            print("📡 发现特征：\(characteristic.uuid)")
//            
//            if(characteristic.uuid.uuidString == "49535343-8841-43F4-A8D4-ECBE34729BB3") {
//                targetCharacteristic = characteristic
//                
//                onReadyToSend?()
//                self.isReadyToConnect = true
//                break
//            }
////            if characteristic.properties.contains(.writeWithoutResponse) {
////                targetCharacteristic = characteristic
////                print("✅ 选中可写特征：\(characteristic.uuid)")
////            }
//        }
//    }
//
//    // MARK: - 写入数据（分包 + 节流）
//    func send(data: Data) {
//        guard let peripheral = targetPeripheral,
//              let characteristic = targetCharacteristic else {
//            print("❌ 外设或特征未就绪")
//            return
//        }
//
//        // 按 MTU 分包
//        let packets = stride(from: 0, to: data.count, by: mtuLimit).map {
//            data.subdata(in: $0..<min($0 + mtuLimit, data.count))
//        }
//
//        sendQueue.append(contentsOf: packets)
//        sendNext(peripheral: peripheral, characteristic: characteristic)
//    }
//
//    private func sendNext(peripheral: CBPeripheral, characteristic: CBCharacteristic) {
//        guard isReadyToSend, !sendQueue.isEmpty else { return }
//
//        isReadyToSend = false
//        let packet = sendQueue.removeFirst()
//        peripheral.writeValue(packet, for: characteristic, type: .withoutResponse)
//        print("发送")
//        // 模拟系统处理延迟，过快可能堵塞
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.005) {
//            self.isReadyToSend = true
//            self.sendNext(peripheral: peripheral, characteristic: characteristic)
//        }
//    }
//
//    // MARK: - 系统缓冲区恢复回调
//    func peripheralIsReady(toSendWriteWithoutResponse peripheral: CBPeripheral) {
//        print("🟢 系统缓冲区恢复可写")
//        isReadyToSend = true
//        if let ch = targetCharacteristic {
//            sendNext(peripheral: peripheral, characteristic: ch)
//        }
//    }
//}



import CoreBluetooth
import Foundation

class AngenlBLEManagerWithR: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    private var centralManager: CBCentralManager!
    private var targetPeripheral: CBPeripheral?
    private var targetCharacteristic: CBCharacteristic?
    private var readyCharacteristic: CBCharacteristic?

    private var totalBytesSent: Int = 0
    private var speedTimer: Timer?
    private var sendStartTime: Date?
    private var targetName: String
    private var sendQueue = [Data]()
    var isReadyToConnect = false
    var onReadyToSendR: (() -> Void)? // 新增回调，连接 + 可写特征准备好时触发
    var onDisconnected: (() -> Void)?
    var onAllDataSent: (() -> Void)? // 队列发送完成回调
    var onFailed: ((Error?) -> Void)?
    private var lastSendTime = Date()
    private var isSending = false
    private var isSendingNow = false
    private var isReading = false
    private let mtuLimit = 182
    private var canSendDataLength: Int = 0;
    private var getWiteCharacter = false
    private var getReadCharacter = false
    // MARK: - 初始化
    init(targetName: String) {
        self.targetName = targetName
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: .main)
    }

    // MARK: - 扫描和连接
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            print("🔍 开始扫描目标蓝牙：\(targetName)")
            centralManager.scanForPeripherals(withServices: nil, options: nil)
        } else {
            print("⚠️ 蓝牙不可用，状态：\(central.state.rawValue)")
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        //if peripheral.name == targetName
        if let name = peripheral.name, name.contains(targetName){
            print("✅ 找到目标蓝牙设备：\(targetName)")
            targetPeripheral = peripheral
            centralManager.stopScan()
            centralManager.connect(peripheral, options: nil)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        print("🔗 已连接：\(peripheral.name ?? "")")
        peripheral.delegate = self
        peripheral.discoverServices(nil)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        for service in peripheral.services ?? [] {
            peripheral.discoverCharacteristics(nil, for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {

        
        for characteristic in service.characteristics ?? [] {
            if(characteristic.uuid.uuidString == "49535343-8841-43F4-A8D4-ECBE34729BB3") {
                targetCharacteristic = characteristic
                print("getttt1")
                getWiteCharacter = true
                print(getWiteCharacter)
                print(getReadCharacter)
                
               
            }
            if(characteristic.uuid.uuidString == "FEC9") {
                readyCharacteristic = characteristic
                getReadCharacter = true
                print("getttt")
                print(getWiteCharacter)
                print(getReadCharacter)
                
                //peripheral.readValue(for: self.readCharacteristic)
               // peripheral.setNotifyValue(true, for: self.readCharacteristic)
                
            }
            if(getWiteCharacter && getReadCharacter){
                getWiteCharacter = false
                getReadCharacter = false
                onReadyToSendR?()
                self.isReadyToConnect = true
                break
            }
            
//            if characteristic.properties.contains(.writeWithoutResponse) {
//                print("✳️ 找到写入特征：\(characteristic.uuid.uuidString)")
//                targetCharacteristic = characteristic
//            }
        }
    }

    // MARK: - 发送逻辑（自然流控制）
    func send(data: Data) {
        guard let peripheral = targetPeripheral,
              let characteristic = targetCharacteristic else {
            print("⚠️ 外设或特征未就绪，无法发送")
            return
        }

        // 分包：按 MTU 大小切
        //let mtu = peripheral.maximumWriteValueLength(for: .withoutResponse)
        let chunks = stride(from: 0, to: data.count, by: mtuLimit).map {
            data.subdata(in: $0 ..< min($0 + mtuLimit, data.count))
        }
        sendQueue.append(contentsOf: chunks)
        
        // 如果当前没在发送，则启动发送流程
        if !isSendingNow {
            isSendingNow = true
            readData()
            //sendNext(peripheral: peripheral, characteristic: characteristic)
        }
    }
    private func sendNext(peripheral: CBPeripheral, characteristic: CBCharacteristic) {
        

        if sendStartTime == nil { startSpeedMeasurement() }


            isSending = true
            var sendCount = 0
            
            let maxBurst = canSendDataLength-3000// 读区下位机可发送的buffer大小

            while !sendQueue.isEmpty,
                  sendCount < maxBurst {
                let packet = sendQueue.removeFirst()
                totalBytesSent += packet.count
                peripheral.writeValue(packet, for: characteristic, type: .withoutResponse)
                Thread.sleep(forTimeInterval: 0.075)
                lastSendTime = Date()
                sendCount += mtuLimit
            }
        
        
        

        guard !sendQueue.isEmpty else {
            isSending = false
            stopSpeedMeasurement()
            isSendingNow = false
            DispatchQueue.main.async {
            self.onAllDataSent?()
            }
            return
        }
        readData()
    }
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        print("🔌 BLE 已断开: \(error?.localizedDescription ?? "无错误")")
        self.isReadyToConnect = false
        onDisconnected?()
    }
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        print("❌ BLE 连接失败: \(error?.localizedDescription ?? "未知错误")")
        self.isReadyToConnect = false
        onFailed?(error)
    }
//============自动判发送==============================没用============
//    private func sendNext(peripheral: CBPeripheral, characteristic: CBCharacteristic) {
//        
//
//        if sendStartTime == nil { startSpeedMeasurement() }
//
////        isSending = true
////
////        // 自然流控：系统允许时批量发
////        while peripheral.canSendWriteWithoutResponse, !sendQueue.isEmpty {
////            //print("发送成功")
////            let packet = sendQueue.removeFirst()
////            totalBytesSent += packet.count
////            peripheral.writeValue(packet, for: characteristic, type: .withoutResponse)
////            lastSendTime = Date()
////        }
////        
//        isSending = true
//            var sendCount = 0
//            let maxBurst = 1 // 每次批量发5个包（可调）
//
//            while peripheral.canSendWriteWithoutResponse,
//                  !sendQueue.isEmpty,
//                  sendCount < maxBurst {
//                let packet = sendQueue.removeFirst()
//                totalBytesSent += packet.count
//                peripheral.writeValue(packet, for: characteristic, type: .withoutResponse)
//                lastSendTime = Date()
//                sendCount += 1
//            }
//        
//        
//        
//
//        guard !sendQueue.isEmpty else {
//            isSending = false
//            stopSpeedMeasurement()
//            isSendingNow = false
//            DispatchQueue.main.async {
//            self.onAllDataSent?()
//            }
//            return
//        }
//        // 如果系统缓冲区满，则等待系统回调再继续
//        if !peripheral.canSendWriteWithoutResponse {
//            //print("⚠️ 系统缓冲区满，等待回调...")
//        }
//    }

//    // MARK: - 系统缓冲区恢复回调
//    func peripheralIsReady(toSendWriteWithoutResponse  peripheral: CBPeripheral) {
//        guard let ch = targetCharacteristic else { return }
//           
//        // 队列不空时继续发送
//        if !self.sendQueue.isEmpty {
//            
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.065) {
//                    self.sendNext(peripheral: peripheral, characteristic: ch)
//                }
//            //self.sendNext(peripheral: peripheral, characteristic: ch)
//        }
//        // 队列空了就什么都不做，不要在这里触发回调
//            
//    }
 //=============================================================
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard error == nil else { return }
        guard let ch = targetCharacteristic else { return }
        if characteristic == readyCharacteristic, let value = characteristic.value {
            
      
            var  hexString = value.map { String(format: "%02x", $0) }.joined()
            print("hexString:",hexString)
                      //print("Buffer String :", hexString)
            //print(hexString)
            canSendDataLength = parseHexToInt(hexString)
            print("canSendDataLength:",canSendDataLength)
            isReading = false
            if(canSendDataLength<4100)
            {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.065) {
                    self.readData()
                }
                
            }
            else{
                sendNext(peripheral: peripheral, characteristic: ch)
            }
            
            
        }
    }
    func parseHexToInt(_ hexString: String) -> Int {
        var adjustedHexValues = ""

        // 1️⃣ 从 "5A" 开始截取（不区分大小写）
        if let range = hexString.range(of: "5A", options: .caseInsensitive) {
            let trimmedHex = String(hexString[range.upperBound...])  // 截取 5A 之后的部分

            // 2️⃣ 每两位分组解析为 UInt8（16进制）
            let hexSubstrings = stride(from: 0, to: trimmedHex.count, by: 2).map {
                String(trimmedHex[trimmedHex.index(trimmedHex.startIndex, offsetBy: $0)..<trimmedHex.index(trimmedHex.startIndex, offsetBy: $0+2)])
            }

            for hexSubstring in hexSubstrings {
                if let decimalValue = UInt8(hexSubstring, radix: 16) {
                    if decimalValue >= 0x30 { // ASCII '0' = 0x30
                        let adjustedValue = decimalValue - 0x30
                        adjustedHexValues += String(adjustedValue)
                    }
                } else {
                    print("❌ 无法转换 \(hexSubstring)")
                    return 0
                }
            }

            // 3️⃣ 去掉前导 0
            adjustedHexValues = String(adjustedHexValues.drop { $0 == "0" })

            // 4️⃣ 转成 Int
            return Int(adjustedHexValues) ?? 0
        } else {
            print("❌ 没找到 5A")
            return 0
        }
    }
    func startScanAndConnect() {
            print("🔍 开始扫描设备: \(targetName)")
            centralManager.scanForPeripherals(withServices: nil, options: nil)
    }
    func readData() {
        
        guard !isReading else { return }
            isReading = true
        if let peripheral = targetPeripheral, let characteristic = self.readyCharacteristic {
               peripheral.readValue(for: characteristic)
           }
        print("read:",isReading)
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
            //print(String(format: "📶 当前平均速率: %.2f KB/s", kbps))
        }
    }

    // 停止测速
    private func stopSpeedMeasurement() {
        speedTimer?.invalidate()
        speedTimer = nil
    }
    
    func disconnect() {
        if let peripheral = targetPeripheral {
            centralManager.cancelPeripheralConnection(peripheral)
            print("🔌 已手动断开 BLE 连接")
        }
        self.targetPeripheral = nil
        self.targetCharacteristic = nil
        self.isReadyToConnect = false
        self.isSending = false
        self.isSendingNow = false
        self.isReading = false
        self.getWiteCharacter = false
        self.getReadCharacter = false
        self.canSendDataLength = 0
        self.sendQueue.removeAll() // ✅ 清空未发送的数据
    }

    //    func peripheralIsReady(toSendWriteWithoutResponse peripheral: CBPeripheral) {
    //        print("🟢 系统缓冲区恢复可写")
    //        isReadyToSend = true
    //        if let ch = targetCharacteristic {
    //            sendNext(peripheral: peripheral, characteristic: ch)
    //        }
    //    }
}
