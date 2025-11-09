//
//  DotPrinterFullyViewController.swift
//  Runner
//
//  Created by Tht on 7/14/24.
//

import Foundation
import UIKit
import AVKit
import AVFoundation
import Network


class DotPrinterFullyViewController: UIViewController,UIScrollViewDelegate,UITextFieldDelegate,UIPickerViewDataSource, UIPickerViewDelegate,WorkcompleteDelegate, DetectorDelegate,CheckingStatusofActiviotydelegate {
 
    //2025-10-04 ble ZIP by angenl=======
    var angenlbleManagerDot: AngenlBLEManager?
    var angenlbleManagerDotWithR: AngenlBLEManagerWithR?
    var alertAngenlController: UIAlertController?
    //======================
    func didDismissDotDeviceListController() {
        print("DotDeviceListController was dismissed. DotPrinterFullyViewController is visible.")
        let keeeey = "deviceuuiddot"
        if let targetip = retrieveTextFromUserDefaults(key: keeeey) {
            TCPDetector.shared.startTCPConnection(ipaddress: targetip.description)
            print("JJJJJJJJ\(targetip)")
            TCPDetector.shared.delegate = self
        }
    }
    
    func connectedToTheTCP() {
        print("secondname")
        let key = "myTextKeydot"
        if let retrievedText = retrieveTextFromUserDefaults(key: key) {
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0001) {
                self.connectionDeviceLabel.text = retrievedText
                let printcopyhex = "#135713" // Replace with your hex color
                let buttonColorhex = UIColor(hex: printcopyhex)
               
                self.dotVariable.timer?.invalidate()
                self.connectionStatusLabel.text =  self.languageFile.getConnetced(forLanguage:  self.languageCode!)
                self.connectionStatusLabel.textColor = buttonColorhex
                let attributedString = NSMutableAttributedString()
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "Group 1")?.withRenderingMode(.alwaysTemplate)
                imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20)
                let imagePart = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imagePart)
                let textPart = NSAttributedString(string: "  \( self.languageFile.getConnetced(forLanguage:  self.languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16 ), NSAttributedString.Key.foregroundColor: buttonColorhex])
                attributedString.append(textPart)
                self.connectionStatusLabel.attributedText = attributedString
                self.connectionStatusLabel.tintColor = buttonColorhex
                self.dotVariable.previousStatus = "\( self.languageFile.getConnetced(forLanguage:  self.languageCode!))"
                print("secondname")
                
            }
            
        }
        else{
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0001) {
                self.connectionDeviceLabel.text =  self.languageFile.getNotConnected(forLanguage:  self.languageCode!)
                self.connectionDeviceLabel.font = UIFont.systemFont(ofSize: 16.0)
                self.connectionDeviceLabel.textColor = .red
                //deleteKeyFromUserDefaults(key : "myTextKeydot")
                self.isfalied  =  1
                //
                self.dotVariable.timer?.invalidate()
                let printcopyhex = "#FF0000"
                let buttonColorhex = UIColor(hex: printcopyhex)
                if self.dotVariable.previousStatus != "\(self.languageFile.getNotConnected(forLanguage: self.languageCode!))" {
                    self.connectionStatusLabel.text = "  \(self.languageFile.getNotConnected(forLanguage: self.languageCode!))"
                    self.connectionStatusLabel.textColor = buttonColorhex
                    let attributedString = NSMutableAttributedString()
                    let imageAttachment = NSTextAttachment()
                    imageAttachment.image = UIImage(named: "Group 1")?.withRenderingMode(.alwaysTemplate)
                    imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20)
                    let imagePart = NSAttributedString(attachment: imageAttachment)
                    attributedString.append(imagePart)
                    let baselineOffset: CGFloat = 2.0
                    let textPart = NSAttributedString(string: "  \(self.languageFile.getNotConnected(forLanguage: self.languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16), NSAttributedString.Key.foregroundColor: buttonColorhex, NSAttributedString.Key.baselineOffset: baselineOffset])
                    attributedString.append(textPart)
                    self.connectionStatusLabel.attributedText = attributedString
                    self.connectionStatusLabel.tintColor = buttonColorhex
                    self.dotVariable.previousStatus = "\(self.languageFile.getNotConnected(forLanguage: self.languageCode!))"
                    
                }
                //
                
            }
        }
        
    }
    
    func TimeoutAnfFailedToConnect() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0001) {
            self.connectionDeviceLabel.text =  self.languageFile.getNotConnected(forLanguage:  self.languageCode!)
            self.connectionDeviceLabel.font = UIFont.systemFont(ofSize: 16.0)
            self.connectionDeviceLabel.textColor = .red
            //deleteKeyFromUserDefaults(key : "myTextKeydot")
            self.isfalied  =  1
            //
            self.dotVariable.timer?.invalidate()
            let printcopyhex = "#FF0000"
            let buttonColorhex = UIColor(hex: printcopyhex)
            if self.dotVariable.previousStatus != "\(self.languageFile.getNotConnected(forLanguage: self.languageCode!))" {
                self.connectionStatusLabel.text = "  \(self.languageFile.getNotConnected(forLanguage: self.languageCode!))"
                self.connectionStatusLabel.textColor = buttonColorhex
                let attributedString = NSMutableAttributedString()
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "Group 1")?.withRenderingMode(.alwaysTemplate)
                imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20)
                let imagePart = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imagePart)
                let baselineOffset: CGFloat = 2.0
                let textPart = NSAttributedString(string: "  \(self.languageFile.getNotConnected(forLanguage: self.languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16), NSAttributedString.Key.foregroundColor: buttonColorhex, NSAttributedString.Key.baselineOffset: baselineOffset])
                attributedString.append(textPart)
                self.connectionStatusLabel.attributedText = attributedString
                self.connectionStatusLabel.tintColor = buttonColorhex
                self.dotVariable.previousStatus = "\(self.languageFile.getNotConnected(forLanguage: self.languageCode!))"
                
            }
            //
            
        }
        
    }
    

    
    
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
    let statusView = UIView()
    let connectionStatusLabel = UILabel()
    let printerLabel = UILabel()
    let checkboxView = UIView()
    let differLabel = UILabel()
    let checkboxImageView = UIImageView()
    let plusLabel = UILabel()
    let plusImageView = UIImageView()
    let printerNameView = UIView()
    let printerNameLabel = UILabel()
    let connectionDeviceLabel = UILabel()
    let contractView = UIView()
    var contractPrinterLabel = UILabel()
    var contractConnectionStatusLabel = UILabel()
    let getCopiesView = UIView()
    let getCopiesImageView = UIImageView()
    let getCopiesLabel = UILabel()
    let getCopiesTextField = UITextField()
    let toolbar = UIToolbar()
    let pickerView = UIPickerView()
    let getDirectionView = UIView()
    let additionalView = UIView()
    let marginRightView = UIView()
    
    let getRightMArginImageView = UIImageView()
    let getRightMArginLabel = UILabel()
    let getRightMArginTextField = UITextField()
    let marginDownView = UIView()
    let marginDownTextField = UITextField()
    let marginRightTextField = UITextField()
    var printButton = UIButton(type: .system)
    let ariulView = UIView()
    let languageFile = LanguageFile()
    var languageCode:String?
    let  dotVariable = DotVariable()
    var mPlayer: AVAudioPlayer?
    var byteArrayOutputStream = OutputStream.toMemory()
    var backIden: UIBackgroundTaskIdentifier = .invalid
    var connection: NWConnection?
    var currentIndex  = 0
    var start =  false
    var isprinting =  false
    var isfalied = 0
    var musiccode = "0"
    var getDotIpAddress="1"
    typealias ConnectionStatusCallback = (String) -> Void
    override func viewDidLoad() {
        super.viewDidLoad()
        //2025-07-26 by angenl========================
        //self.getDotIpAddress = "TD630-145390(BLE)"
        saveTextToUserDefaults(text: self.getDotIpAddress, key: "deviceuuiddot")
        //=========================================
        self.ui()
        self.removeandrefresh()
        self.stopSilence()
        self.endBack()
        self.connection?.cancel()
        self.connection = nil
        self.start = false
        self.isprinting = false
        do {
                    try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
                    try AVAudioSession.sharedInstance().setActive(true)
                } catch {
                    print("Failed to set up audio session: \(error)")
                }
        
        
        if(isDotIpAddress(self.getDotIpAddress))
        {
            let keeeey = "deviceuuiddot"
            if let targetip = retrieveTextFromUserDefaults(key: keeeey) {
                TCPDetector.shared.startTCPConnection(ipaddress: targetip.description)
                print("JJJJJJJJ\(targetip)")
                TCPDetector.shared.delegate = self
            }
        }
        

    }
    func isDotIpAddress(_ ipAddress: String?) -> Bool {
        guard let ip = ipAddress?.trimmingCharacters(in: .whitespacesAndNewlines),
              !ip.isEmpty else {
            return false
        }

        // IPv4 匹配正则（0–255）
        let regex = #"^(25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)){3}$"#
        return ip.range(of: regex, options: .regularExpression) != nil
    }

    

    @objc func updateConnectionStatus() {
        let key = "myTextKeydot"
        if let retrievedText = retrieveTextFromUserDefaults(key: key) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0001) {
                let printcopyhex = "#135713" // Replace with your hex color
                let buttonColorhex = UIColor(hex: printcopyhex)
               
                self.connectionDeviceLabel.text = retrievedText
                self.connectionDeviceLabel.textColor = .black
                self.connectionStatusLabel.text = self.languageFile.getConnetced(forLanguage: self.languageCode!)
                self.connectionStatusLabel.textColor = buttonColorhex
                let attributedString = NSMutableAttributedString()
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "Group 1")?.withRenderingMode(.alwaysTemplate)
                imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20)
                let imagePart = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imagePart)
                let textPart = NSAttributedString(string: "  \(self.languageFile.getConnetced(forLanguage: self.languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16 ), NSAttributedString.Key.foregroundColor: buttonColorhex])
                attributedString.append(textPart)
                self.connectionStatusLabel.attributedText = attributedString
                self.connectionStatusLabel.tintColor = buttonColorhex
                self.dotVariable.previousStatus = "\(self.languageFile.getConnetced(forLanguage: self.languageCode!))"
              
                self.dotVariable.timer?.invalidate()
               print("AAAAAAAAAA")
                        
                    
            }
            

            
        } else {
        
            let printcopyhex = "#FF0000"
            let buttonColorhex = UIColor(hex: printcopyhex)
            if self.dotVariable.previousStatus != "\(languageFile.getNotConnected(forLanguage: languageCode!))" {
                connectionStatusLabel.text = "  \(languageFile.getNotConnected(forLanguage: languageCode!))"
                connectionStatusLabel.textColor = buttonColorhex
                let attributedString = NSMutableAttributedString()
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "Group 1")?.withRenderingMode(.alwaysTemplate)
                imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20)
                let imagePart = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imagePart)
                let baselineOffset: CGFloat = 2.0
                let textPart = NSAttributedString(string: "  \(languageFile.getNotConnected(forLanguage: languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16), NSAttributedString.Key.foregroundColor: buttonColorhex, NSAttributedString.Key.baselineOffset: baselineOffset])
                attributedString.append(textPart)
                connectionStatusLabel.attributedText = attributedString
                connectionStatusLabel.tintColor = buttonColorhex
                self.dotVariable.previousStatus = "\(languageFile.getNotConnected(forLanguage: languageCode!))"
                
            }

        }
    }

    deinit {
        self.dotVariable.timer?.invalidate()
       
    }
    override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
        print("viewWillAppear")
        }
        
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            
            print("viewDidAppear")
           
        }
        
        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            print("viewWillDisappear")
        }
        
        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
           
            print("viewDidDisappear")
        }
    
}
