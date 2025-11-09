//
//  File.swift
//  TestingBle
//
//  Created by sang on 27/4/24.
//

import Foundation
import CoreBluetooth

protocol BLEManagerDelegate: AnyObject {
    func bleManager(_ bleManager: BLEManager, didDiscoverPeripheral peripheral: CBPeripheral)
    func bleManager(_ bleManager: BLEManager, didConnectToPeripheral peripheral: CBPeripheral)
    func bleManager(_ bleManager: BLEManager, didReceiveData data: Data)
    func bleManager(_ bleManager: BLEManager, didWriteData data: Data, error error: Error?)
    func bleManager(_ bleManager: BLEManager, didDiscoverCharacteristics readCharacteristic: CBCharacteristic?, writeCharacteristic: CBCharacteristic?)
}

class BLEManager: NSObject {
    private var centralManager: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var characteristic: CBCharacteristic?
    weak var delegate: BLEManagerDelegate?
    private var writeCharacteristic : CBCharacteristic!
    private  var readCharacteristic : CBCharacteristic!

    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }

    func startScanning() {
        centralManager.scanForPeripherals(withServices: nil, options: nil)
    }

    func connect(to peripheral: CBPeripheral) {
        self.peripheral = peripheral
        centralManager.connect(peripheral, options: nil)
    }
    func stopscan() {
       
            centralManager.stopScan()
        
    }

    func disconnect() {
        if let peripheral = peripheral {
            centralManager.cancelPeripheralConnection(peripheral)
        }
    }
    func writetoMCU(data: Data, printperipheral :CBPeripheral , printcharacteristic :CBCharacteristic ) {
           
                var chunkSize = 179
                var offset = 0
            var    angenl_Count = 0
                print("AAAASSSAAASSS \(peripheral) \(writeCharacteristic)")
            while offset < data.count {
                let chunkLength = min(data.count - offset, chunkSize)
                let chunkData = data.subdata(in: offset..<offset + chunkLength)
                printperipheral.writeValue(chunkData, for: printcharacteristic, type: .withoutResponse)
                offset += chunkLength
                angenl_Count = angenl_Count + 1
               
                    Thread.sleep(forTimeInterval: 0.025)
                
            }
                
                delegate?.bleManager(self, didWriteData: data, error: nil)
            
        }
    func ESCwrite(data: Data, howmanycopy : Int!) {
        if let peripheral = peripheral, let characteristic = self.writeCharacteristic {
            print(data.count)
            var chunkSize = 170
            var offset = 0
            print("KKKKUJjjfg")
            
            Thread.sleep(forTimeInterval: 1.0)
            delegate?.bleManager(self, didWriteData: data, error: nil)
        }
    }
    func write(data: Data) {
        if let peripheral = peripheral, let characteristic = self.writeCharacteristic {
            print(data.count)
           // Thread.sleep(forTimeInterval: 0.035)
             //peripheral.writeValue(data, for: characteristic, type: .withoutResponse)
            var chunkSize = 170
            var offset = 0
            
            while offset < data.count {
                let chunkLength = min(data.count - offset, chunkSize)
                let chunkData = data.subdata(in: offset..<offset + chunkLength)
                peripheral.writeValue(chunkData, for: writeCharacteristic, type: .withoutResponse)
                offset += chunkLength
                Thread.sleep(forTimeInterval: 0.045)
            }
            delegate?.bleManager(self, didWriteData: data, error: nil)
        }
    }
    func writeWithoutPlus(data: Data) {
        if let peripheral = peripheral, let characteristic = self.writeCharacteristic {
            print(data.count)
           // Thread.sleep(forTimeInterval: 0.035)
             //peripheral.writeValue(data, for: characteristic, type: .withoutResponse)
            var chunkSize = 179
            var offset = 0
            var    angenl_Count = 0
            
            while offset < data.count {
                let chunkLength = min(data.count - offset, chunkSize)
                let chunkData = data.subdata(in: offset..<offset + chunkLength)
                peripheral.writeValue(chunkData, for: writeCharacteristic, type: .withoutResponse)
                offset += chunkLength
                angenl_Count = angenl_Count + 1
                if (angenl_Count > 50 && angenl_Count <= 100)
                {
                    Thread.sleep(forTimeInterval: 0.025)
                }
                else if (angenl_Count > 100 && angenl_Count <= 150)
                {
                    Thread.sleep(forTimeInterval: 0.027)
                }
                
                else if (angenl_Count > 150 && angenl_Count <= 200)
                {
                    Thread.sleep(forTimeInterval: 0.030)
                }
                else if (angenl_Count > 200 && angenl_Count <= 250)
                {
                    Thread.sleep(forTimeInterval: 0.033)
                }
                 
                else if (angenl_Count > 250 && angenl_Count <= 300)
                {
                    Thread.sleep(forTimeInterval: 0.035)
                }
                 
                else if (angenl_Count > 300 && angenl_Count <= 350)
                {
                    Thread.sleep(forTimeInterval: 0.037)
                }
                else if (angenl_Count > 350 && angenl_Count <= 400)
                {
                    Thread.sleep(forTimeInterval: 0.040)
                }
                else if (angenl_Count > 400 && angenl_Count <= 450)
                {
                    Thread.sleep(forTimeInterval: 0.043)
                }
                else if (angenl_Count > 450 && angenl_Count <= 500)
                {
                    Thread.sleep(forTimeInterval: 0.045)
                }
                else if (angenl_Count > 500 && angenl_Count <= 550)
                {
                    Thread.sleep(forTimeInterval: 0.047)
                }
                else if (angenl_Count > 550 && angenl_Count <= 600)
                {
                    Thread.sleep(forTimeInterval: 0.050)
                }
                else if (angenl_Count > 600)
                {
                    Thread.sleep(forTimeInterval: 0.050)
                }
                else
                {
                    Thread.sleep(forTimeInterval: 0.020)
                }
                print("chunkLength : \(chunkLength)")
            }
            delegate?.bleManager(self, didWriteData: data, error: nil)
        }
    }
    func readData() {
        if let peripheral = peripheral, let characteristic = self.readCharacteristic {
               peripheral.readValue(for: characteristic)
           }
       }
}

extension BLEManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            startScanning()
        } else {
            
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        delegate?.bleManager(self, didDiscoverPeripheral: peripheral)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        delegate?.bleManager(self, didConnectToPeripheral: peripheral)
        peripheral.delegate = self
        peripheral.discoverServices(nil)
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        // Handle disconnection
    }
    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
            if let error = error {
                print("Error writing value: \(error.localizedDescription)")
                delegate?.bleManager(self, didWriteData: characteristic.value ?? Data(), error: error)
            } else {
                delegate?.bleManager(self, didWriteData: characteristic.value ?? Data(), error: nil)
            }
        
        }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        if let characterArray = service.characteristics {
            for cc in characterArray {
                if(cc.uuid.uuidString == "49535343-8841-43F4-A8D4-ECBE34729BB3") {
                    self.writeCharacteristic = cc
                    
                    print("getttt")
                }
                if(cc.uuid.uuidString == "FEC9") {
                    self.readCharacteristic = cc
                    print("getttt")
                    peripheral.readValue(for: self.readCharacteristic)
                    peripheral.setNotifyValue(true, for: self.readCharacteristic)
                    
                }
                delegate?.bleManager(self, didDiscoverCharacteristics : self.readCharacteristic,writeCharacteristic: self.writeCharacteristic)
            }
        }
       
    }
}

extension BLEManager: CBPeripheralDelegate {
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let servicePeripheral = peripheral.services {
            for service in servicePeripheral {
                peripheral.discoverCharacteristics(nil, for: service)
            }
        }
    }



    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        if let data = characteristic.value {
            delegate?.bleManager(self, didReceiveData: data)
            print(data)
        }
    }
}
