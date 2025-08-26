//
//  Allextensions.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import Foundation
//
//  Allextensions.swift
//  Runner
//
//  Created by sang on 8/2/24.
//

import Foundation
extension PDFFullViewController {
    func savedpreviousData(){
       
        if let retrievedDensityValue = retrieveTextFromUserDefaults(key: "Density") {
            
            valueLabel.text = retrievedDensityValue
           if  let density_previousInt = Float(retrievedDensityValue)
            {
               densitySlider.value = density_previousInt
            }
            
        }
        if let retrievedPrinterSpeedValue = retrieveTextFromUserDefaults(key: "printer_speed") {
           // print("Printer Speed: \(retrievedPrinterSpeedValue)")
            speedTextField.text = retrievedPrinterSpeedValue
        }
        if let retrievedPrinterConstractValue = retrieveTextFromUserDefaults(key: "constract") {
            //print("Printer Speed: \(retrievedPrinterConstractValue)")
            selectContrastLabel.text = retrievedPrinterConstractValue
            
        }
        if let retrivedplusvalue = retrieveTextFromUserDefaults(key: "plus") {
            //print("Printer Speed: \(retrievedPrinterConstractValue)")
            if (retrivedplusvalue == "1")
            {
                isChecked_plus = true
                plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
            }
            else{
                isChecked_plus = false
                plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
                
            }
            
        }
        //deff
        if let retriveddeffvalue = retrieveTextFromUserDefaults(key: "deff") {
            //print("Printer Speed: \(retrievedPrinterConstractValue)")
            if (retriveddeffvalue == "1")
            {
                isChecked = true
                checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
            }
            else{
                isChecked = false
                checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
                
            }
            
        }
       
    }
   
}

extension PDFFullViewController {
    func showToast(message: String, seconds: Double) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.view.backgroundColor = .black
        alert.view.alpha = 0.5
        alert.view.layer.cornerRadius = 15
        self.present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + seconds) {
            alert.dismiss(animated: true)
        }
    }
}
