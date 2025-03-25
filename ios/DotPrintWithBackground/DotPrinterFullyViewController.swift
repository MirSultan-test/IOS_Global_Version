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


class DotPrinterFullyViewController: UIViewController,UIScrollViewDelegate,UITextFieldDelegate,UIPickerViewDataSource, UIPickerViewDelegate,WorkcompleteDelegate {
    
    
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
    override func viewDidLoad() {
        super.viewDidLoad()
        self.ui()
        do {
                    try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
                    try AVAudioSession.sharedInstance().setActive(true)
                } catch {
                    print("Failed to set up audio session: \(error)")
                }
    }
    @objc func updateConnectionStatus() {
        let key = "myTextKeydot"
        if let retrievedText = retrieveTextFromUserDefaults(key: key) {
            let printcopyhex = "#135713" // Replace with your hex color
            let buttonColorhex = UIColor(hex: printcopyhex)
            connectionDeviceLabel.text = retrievedText
            connectionStatusLabel.text = languageFile.getConnetced(forLanguage: languageCode!)
            connectionStatusLabel.textColor = buttonColorhex
            let attributedString = NSMutableAttributedString()
            let imageAttachment = NSTextAttachment()
            imageAttachment.image = UIImage(named: "Group 1")?.withRenderingMode(.alwaysTemplate)
            imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20)
            let imagePart = NSAttributedString(attachment: imageAttachment)
            attributedString.append(imagePart)
            let textPart = NSAttributedString(string: "  \(languageFile.getConnetced(forLanguage: languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16 ), NSAttributedString.Key.foregroundColor: buttonColorhex])
            attributedString.append(textPart)
            connectionStatusLabel.attributedText = attributedString
            connectionStatusLabel.tintColor = buttonColorhex
            self.dotVariable.previousStatus = "\(languageFile.getConnetced(forLanguage: languageCode!))"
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
}
