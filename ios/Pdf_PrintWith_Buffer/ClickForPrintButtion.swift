//
//  ClickForPrintButtion.swift
//  Runner
//
//  Created by Tht on 5/5/24.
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
import CoreBluetooth
import SPIndicator
import SVProgressHUD
import DataCompression
import Combine
extension PDFBufferCompleteController{
    func print_steepCPCL()
    {
        self.new_buffer = 0
        self.buffer_amoount = 0
        let printCopyValue = self.countTextField.text
        let densityValue = self.valueLabel.text
        let printerSpeedValue = self.speedTextField.text
        let  constract_value = self.selectContrastLabel.text
        let device_anmetext = self.printerLabel.text
        let key = "myTextKey"
        let deviceuuid_key = "deviceuuid"
        if device_anmetext! == "Printer"
        {
            self.printButton.isEnabled = true
            SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
        }
        else {
            for peripheral in discoveredPeripherals {
                if let name = peripheral.name, name.contains(device_anmetext!) {
                    print("Found peripheral with name: \(name)")
                    bleManager?.connect(to: peripheral)
                   self.showLoadingAlert()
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
                    if (isChecked == true)
                    {
                        saveTextToUserDefaults(text: "1", key: "deff")
                    }
                    else{
                        saveTextToUserDefaults(text: "0", key: "deff")
                    }
                    break
                }
                else {
                    self.printButton.isEnabled = true
                }
                
            }
        }
       
    }
    func print_steep22()
    {
        self.new_buffer = 0
        self.buffer_amoount = 0
        let printCopyValue = self.countTextField.text
        let densityValue = self.valueLabel.text
        let printerSpeedValue = self.speedTextField.text
        let  constract_value = self.selectContrastLabel.text
        let device_anmetext = self.printerLabel.text
        let key = "myTextKey"
        let deviceuuid_key = "deviceuuid"
        if device_anmetext! == "Printer"
        {
            self.printButton.isEnabled = true
            SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
        }
        else {
            for peripheral in discoveredPeripherals {
                if let name = peripheral.name, name.contains(device_anmetext!) {
                    print("Found peripheral with name: \(name)")
                   bleManager?.connect(to: peripheral)
                   self.showLoadingAlert()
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
                    if (isChecked == true)
                    {
                        saveTextToUserDefaults(text: "1", key: "deff")
                    }
                    else{
                        saveTextToUserDefaults(text: "0", key: "deff")
                    }
                    break
                }
                else {
                    self.printButton.isEnabled = true
                }
                
            }
        }
        
     
    }
    func showLoadingAlert() {
        DispatchQueue.main.async {
            self.dismissLoadingAlert()
            let alertController = UIAlertController(title: self.languageFile.getNoticeded(forLanguage: self.languageCode!), message: "\n\n", preferredStyle: .alert)
                    let indicator = UIActivityIndicatorView(style: .medium)
                    indicator.center = CGPoint(x: 135.0, y: 65.5)
                    indicator.color = .gray
                    indicator.startAnimating()
                    alertController.view.addSubview(indicator)
            self.present(alertController, animated: true, completion: nil)
        }
    }
    func dismissLoadingAlert() {
        DispatchQueue.main.async {
            if let alertController = self.alertController, alertController.isBeingPresented {
                alertController.dismiss(animated: true, completion: nil)
            }
        }
    }
}
