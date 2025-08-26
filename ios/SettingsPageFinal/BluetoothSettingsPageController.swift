//
//  BluetoothSettingsPageController.swift
//  Runner
//
//  Created by sang on 30/6/24.
//

import UIKit
import CoreBluetooth

class BluetoothSettingsPageController: UIViewController,CBCentralManagerDelegate, CBPeripheralDelegate,UIScrollViewDelegate,UITextFieldDelegate {
    let blevariable = Blevariable()
    let languageFile = LanguageFile()
    let showPasswordButton = UIButton(type: .custom)
    let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let label: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textColor = .black
        label.font = UIFont.systemFont(ofSize: 12)
        return label
    }()
    let plusImageView = UIImageView()
    let leftLabel = UILabel()
    let contractView = UIView()
    var contractPrinterLabel = UILabel()
    var contractConnectionStatusLabel = UILabel()
    let usernameTextField = UITextField()
    let plusLabel = UILabel()
    
    let checkboxView = UIView()
    let differLabel = UILabel()
    let checkboxImageView = UIImageView()
    let statusView = UIView()
    let connectionStatusLabel = UILabel()
    let printerLabel = UILabel()
    let printerNameView = UIView()
    let printerNameLabel = UILabel()
    let connectionDeviceLabel = UILabel()
    let passwordTextField1111 = UITextField()
    var printButton = UIButton(type: .system)
    let pickerView = UIPickerView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.uisetup()
        self.blevariable.centralManager = CBCentralManager(delegate: self, queue: nil)
        if (   self.blevariable.centralManager == nil) {
            self.blevariable.centralManager = CBCentralManager.init(delegate: self, queue: nil, options: nil)
       }
        disconnectFromPeripheral()
        
        
        
    }
    @objc func updateConnectionStatus() {
        let key = "myTextKeysettings"
        
        if let retrievedText = retrieveTextFromUserDefaults(key: key) {
            printerNameView.isHidden =  false
            contractView.isHidden = false
            printButton.isHidden = false
            let printcopyhex = "#135713" // Replace with your hex color
            let buttonColorhex = UIColor(hex: printcopyhex)
            
            connectionStatusLabel.text = languageFile.getConnetced(forLanguage: self.blevariable.languageCode!)
            connectionStatusLabel.textColor = buttonColorhex
            let attributedString = NSMutableAttributedString()
            let imageAttachment = NSTextAttachment()
            imageAttachment.image = UIImage(named: "bluetooth_image")?.withRenderingMode(.alwaysTemplate)
            imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20)
            let imagePart = NSAttributedString(attachment: imageAttachment)
            attributedString.append(imagePart)
            let textPart = NSAttributedString(string: "  \(languageFile.getConnetced(forLanguage: self.blevariable.languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16 ), NSAttributedString.Key.foregroundColor: buttonColorhex])
            attributedString.append(textPart)
            connectionStatusLabel.attributedText = attributedString
            connectionStatusLabel.tintColor = buttonColorhex
            self.blevariable.previousStatus = "\(languageFile.getConnetced(forLanguage: self.blevariable.languageCode!))"
        } else {
            printerNameView.isHidden =  true
            contractView.isHidden = true
            printButton.isHidden = true
            let printcopyhex = "#FF0000"
            let buttonColorhex = UIColor(hex: printcopyhex)
            if   self.blevariable.previousStatus != "\(languageFile.getNotConnected(forLanguage: self.blevariable.languageCode!))" {
                connectionStatusLabel.text = "  \(languageFile.getNotConnected(forLanguage: self.blevariable.languageCode!))"
                connectionStatusLabel.textColor = buttonColorhex
                let attributedString = NSMutableAttributedString()
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "bluetooth_image")?.withRenderingMode(.alwaysTemplate)
                imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20)
                let imagePart = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imagePart)
                let baselineOffset: CGFloat = 2.0
                let textPart = NSAttributedString(string: "  \(languageFile.getNotConnected(forLanguage: self.blevariable.languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16), NSAttributedString.Key.foregroundColor: buttonColorhex, NSAttributedString.Key.baselineOffset: baselineOffset])
                attributedString.append(textPart)
                connectionStatusLabel.attributedText = attributedString
                connectionStatusLabel.tintColor = buttonColorhex
                self.blevariable.previousStatus = "\(languageFile.getNotConnected(forLanguage: self.blevariable.languageCode!))"
            }
            
        }
    }
    
    deinit {
        self.blevariable.timer?.invalidate()
        
    }
}
