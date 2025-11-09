//
//  PrintsettingsExtensiitons.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import Foundation
//
//  PrintsettingsExtensiitons.swift
//  Runner
//
//  Created by sang on 8/2/24.
//

import Foundation
import UIKit
import UIKit
import CoreBluetooth
import UIKit
import CoreBluetooth
import UIKit
import SPIndicator
import SVProgressHUD
import DataCompression
import UIKit
import Combine

extension PDFFullViewController{
    func print_steepCPCL()
    {
  
        
        let printCopyValue = countTextField.text
        let densityValue = valueLabel.text
        let printerSpeedValue = speedTextField.text
        let  constract_value = selectContrastLabel.text
       
        let key = "myTextKey"
        let deviceuuid_key = "deviceuuid"
       
        
        
        if let BEAN_NAME = retrieveTextFromUserDefaults(key: key) {
            if let storedPeripheralUUID = retrieveTextFromUserDefaults(key: deviceuuid_key)
            {
                if let foundPeripheral = discoveredPeripherals.first(where: { $0.identifier.uuidString == storedPeripheralUUID }) {
                    showLoadingAlert()
                    self.peripheral = foundPeripheral
                    if self.peripheral.state == .disconnected {
                        self.peripheral = foundPeripheral
                        self.peripheral = foundPeripheral
                        self.peripheral.delegate = self

                        //self.manager.connect(self.peripheral, options: nil)
                       // connection
                        self.myBluetoothPeripheral = peripheral     //save peripheral
                        self.myBluetoothPeripheral.delegate = self
                        
                        manager.stopScan()                          //stop scanning for peripherals
                        manager.connect(myBluetoothPeripheral, options: nil) //connect to my peripheral
                        //connection
                        
                        self.currentIndex = currentIndex + 1
                    }
                    else{
                        
                     //   print("yes")
                        self.peripheral = foundPeripheral
                        //disconnectFromPeripheral11(found: foundPeripheral)
                        self.peripheral.delegate = self
                        self.myBluetoothPeripheral = peripheral     //save peripheral
                        self.myBluetoothPeripheral.delegate = self
                        
                        manager.stopScan()                          //stop scanning for peripherals
                        manager.connect(myBluetoothPeripheral, options: nil) //connect to my peripheral

                       // self.manager.connect(self.peripheral, options: nil)
                        self.currentIndex = currentIndex + 1
                    }
                    
                    
                   
                    
                    //saving data
                    saveTextToUserDefaults(text: densityValue!, key: "Density")
                    saveTextToUserDefaults(text: printerSpeedValue!, key: "printer_speed")
                    saveTextToUserDefaults(text: constract_value!, key: "constract")
                    if (isChecked_plus == true)
                    {
                        saveTextToUserDefaults(text: "1", key: "plus")
                    }
                    else{
                        saveTextToUserDefaults(text: "0", key: "plus")
                    }
                    //deff
                    
                    if (isChecked == true)
                    {
                        saveTextToUserDefaults(text: "1", key: "deff")
                    }
                    else{
                        saveTextToUserDefaults(text: "0", key: "deff")
                    }
                    
                   
                    
                   
                } else {
                   
                  
                   SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(BEAN_NAME) \(languageFile.getPrint_Failed_message(forLanguage: languageCode!))", preset: .error, from: .bottom)
                }
            }
            else{
                
               
                SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
            }
           
            
        } else {
          
           
            SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
        }
        
    }
    func print_steep22()
    {
  
       
        let printCopyValue = countTextField.text
        let densityValue = valueLabel.text
        let printerSpeedValue = speedTextField.text
        let  constract_value = selectContrastLabel.text
       
        let key = "myTextKey"
        let deviceuuid_key = "deviceuuid"
       
        
        
        if let BEAN_NAME = retrieveTextFromUserDefaults(key: key) {
            if let storedPeripheralUUID = retrieveTextFromUserDefaults(key: deviceuuid_key)
            {
                if let foundPeripheral = discoveredPeripherals.first(where: { $0.identifier.uuidString == storedPeripheralUUID }) {
                    showLoadingAlert()
                    // Peripheral with the specified name found
                    // You can now use foundPeripheral for further actions
                   //disconnectFromPeripheral()
                    self.peripheral = foundPeripheral
                    if self.peripheral.state == .disconnected {
                        self.peripheral = foundPeripheral
                        self.peripheral = foundPeripheral
                        
                        //disconnectFromPeripheral11(found: foundPeripheral)
                        self.peripheral.delegate = self

                        self.centralManager.connect(self.peripheral, options: nil)
                       // print("NOO")
                        self.currentIndex = currentIndex + 1
                    }
                    else{
                        
                     //   print("yes")
                        self.peripheral = foundPeripheral
                        //disconnectFromPeripheral11(found: foundPeripheral)
                        self.peripheral.delegate = self

                        self.centralManager.connect(self.peripheral, options: nil)
                        self.currentIndex = currentIndex + 1
                    }
                    
                    //saveTextToUserDefaults(text: printCopyValue!, key: "print_copy")
                    saveTextToUserDefaults(text: densityValue!, key: "Density")
                    saveTextToUserDefaults(text: printerSpeedValue!, key: "printer_speed")
                    saveTextToUserDefaults(text: constract_value!, key: "constract")
                    if (isChecked_plus == true)
                    {
                        saveTextToUserDefaults(text: "1", key: "plus")
                    }
                    else{
                        saveTextToUserDefaults(text: "0", key: "plus")
                    }
                    //deff
                    
                    if (isChecked == true)
                    {
                        saveTextToUserDefaults(text: "1", key: "deff")
                    }
                    else{
                        saveTextToUserDefaults(text: "0", key: "deff")
                    }
                    
                   
                    
                   // print("Found\(foundPeripheral)")
                } else {
                   
                    // Peripheral with the specified name not found
                   // print("Peripheral with name \(BEAN_NAME) not found.")
                   SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(BEAN_NAME) \(languageFile.getPrint_Failed_message(forLanguage: languageCode!))", preset: .error, from: .bottom)
                }
            }
            else{
               
             //   print("Text not found in UserDefaults.")
                SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
            }
           
            
        } else {
            
            //print("Text not found in UserDefaults.")
            SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
        }
        
    }
}
