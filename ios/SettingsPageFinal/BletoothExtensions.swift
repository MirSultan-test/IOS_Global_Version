//
//  BletoothExtensions.swift
//  Runner
//
//  Created by Tht on 7/1/24.
//
import Foundation
import CoreBluetooth
import SPIndicator

extension BluetoothSettingsPageController {
    func startScanning() {
        self.blevariable.centralManager.scanForPeripherals(withServices: nil, options: nil)
    }

    func stopScanning() {
        self.blevariable.centralManager.stopScan()
    }
    func restartScanning() {
        self.blevariable.discoveredPeripherals.removeAll()
        startScanning()
    }
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
           
        } else {
            
        }
    }
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi: NSNumber) {
    
        self.blevariable.discoveredPeripherals.append(peripheral)

        print("Peripheral added to the list: \(peripheral)")
           
        let key = "myTextKeysettings"
        if let ble_device = retrieveTextFromUserDefaults(key: key) {
            print("jjjj \(ble_device)")
            if let peripheralName = peripheral.name, peripheralName.contains(ble_device) {
                self.blevariable.peripheral = peripheral
                print(self.blevariable.peripheral)
                self.blevariable.centralManager.stopScan()
                self.blevariable.centralManager.connect(self.blevariable.peripheral)
            }
            print(ble_device)
        }
              
    }
    func retrieveTextFromUserDefaults(key: String) -> String? {
        return UserDefaults.standard.string(forKey: key)
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        if let error = error {
            print("Failed to connect to peripheral: \(error.localizedDescription)")
            SPIndicator.present(title: "\(languageFile.getFailed(forLanguage:  self.blevariable.languageCode!))", message: "\(error.localizedDescription)", preset: .error, from: .bottom)
        } else {
            print("Failed to connect to peripheral")
            SPIndicator.present(title: "\(languageFile.getFailed(forLanguage:  self.blevariable.languageCode!))", message: "\(languageFile.getFailed_message(forLanguage:  self.blevariable.languageCode!))", preset: .error, from: .bottom)
        }
        // Perform any necessary error handling or recovery steps
        
    }
   
   @objc  func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
       self.blevariable.isMyPeripheralConected = true
             peripheral.delegate = self
             peripheral.discoverServices(nil)
         
   }
  

    func centralManager(_ central: CBCentralManager, connectionEventDidOccur event: CBConnectionEvent, for peripheral: CBPeripheral) {
        print("not connect")
    }
     
     func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
                  guard let services = peripheral.services else { return }
         let printerCharacteristicUUID = CBUUID(string: "49535343-8841-43F4-A8D4-ECBE34729BB3")
                  for service in services {
                      if service.uuid == self.blevariable.serviceUUID {
                          print("LLLLKKKK")
                          peripheral.discoverCharacteristics([printerCharacteristicUUID], for: service)
                      }
                    //peripheral.discoverCharacteristics(nil, for: service)
                    //  print("Discoveri")
                      
                  }
              }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
       
        
        
                guard let characteristics = service.characteristics else { return }
                
        for characteristic in characteristics {
            
            if(characteristic.uuid == CBUUID(string: "49535343-8841-43F4-A8D4-ECBE34729BB3"))
            {
                
                print(characteristic)
                self.blevariable.writeCharacteristic = characteristic
                
               
              
                let wifiName = self.blevariable.selectedOption!
                    let wifiPassword = self.passwordTextField1111.text!
                  self.convertWifiCredentialsToByteArray(wifiName: wifiName, wifiPassword: wifiPassword)
               
               //let wifiName = "tht"//self.selectedOption!
             //  let wifiPassword = "tht12345abc"//self.passwordTextField.text!
              // convertWifiCredentialsToByteArray(wifiName: wifiName, wifiPassword: wifiPassword)
               
                
                
            }
            
        }
                }
    func disconnectFromPeripheral() {
        if let peripheral = self.blevariable.peripheral {
            self.blevariable.centralManager?.cancelPeripheralConnection(peripheral)
        }
    }
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
       
        SPIndicator.present(title: "\(languageFile.getConnetced(forLanguage: self.blevariable.languageCode!))", message: "\(languageFile.getConnetced(forLanguage: self.blevariable.languageCode!))  \(peripheral.name)", preset: .done, from: .bottom)
    }
    func convertWifiCredentialsToByteArray(wifiName: String, wifiPassword: String) {
        var wifiByte = [UInt8]()
        var j = 0

        wifiByte.append(0x1B)
        j += 1
        wifiByte.append(0x0B)
        j += 1
        wifiByte.append(0x0E)
        j += 1
        
        for char in wifiName.utf8 {
            wifiByte.append(char)
            j += 1
        }
        
        wifiByte.append(0x0B)
        j += 1
        
        for char in wifiPassword.utf8 {
            wifiByte.append(char)
            j += 1
        }
        
        wifiByte.append(0x0A)
        j += 1

        sendWifiToMcu(wifiByte)
    }
    func sendWifiToMcu(_ wifiByte: [UInt8]) {
        let wifiData = Data(wifiByte)
       // peripheral.writeValue(chunkData, for: characteristic, type: .withoutResponse)
        self.blevariable.peripheral.writeValue(wifiData, for: self.blevariable.writeCharacteristic, type: .withoutResponse)
        print(wifiByte)
        //self.dismiss(animated: true, completion: nil)
      
      
    }
        
}
