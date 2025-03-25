//
//  ControllSection.swift
//  Runner
//
//  Created by sang on 16/7/24.
//

import Foundation
//
//  ControllSection.swift
//  Runner
//
//  Created by Tht on 7/14/24.
//

import Foundation
import AVFoundation
import Network
extension DotPrinterFullyViewController{
    func GetEndAtLastpage() {
        if (self.dotVariable.allpdfimages.count == 1)
        {
            self.checkingcopythendismiss()
        }
        else  {
            self.checkingcopythendismissinmultiple()
        }
    }
    func chunkSendingDidComplete() {
        print("kkk8")
    }
    
    func sendnextchunk() {
        self.currentIndex = self.currentIndex + 1
              if self.currentIndex < self.dotVariable.dataChunks.count
              {
                  
                  let chunkData = self.dotVariable.dataChunks[self.currentIndex]
                  TCPIPCOnnectionManagerForPrint.shared.sendchunkdata(data: chunkData )
                  
                 
              }
              else {
                  print("onepagecomplete")
                  TCPIPCOnnectionManagerForPrint.shared.delegate?.onepagecomplete()
                  
              }
        
        print("kkk7")
    }
    
    func getbufferdata() {
        print("kkk6")
        TCPIPCOnnectionManagerForPrint.shared.receiveDataContinuously()
    }
    
    func onepagecomplete() {
        print("kkk5")
      
    }
    
    func senddata(connection: NWConnection?) {
               self.connection = connection
                TCPIPCOnnectionManagerForPrint.shared.sendDataAndGetData()
        let key = "myTextKeydot"
        if let retrievedText = retrieveTextFromUserDefaults(key: key) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0001) {
                self.connectionDeviceLabel.text = retrievedText
                self.connectionDeviceLabel.textColor = .black
                self.dotVariable.timer?.invalidate()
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
                print("KKKKKKKKsssss")
               
               
            }
            
        }
    }
    
    func chunkSendingDidFailWithError(_ error: any Error) {
        print("kkk2")
    }
    
    func connectionCallback(connection: NWConnection?) {
        print("kkk3")
    }
    
    
    func didReceiveData(_ data: Data) {
        if (self.start == true)
        {
            self.start = false
            DispatchQueue.main.async {
                       self.dismissloading()
                      self.showLoadingAlert()
                  self.sendtoprint()
                   }
        }
       
        
    }
    
    func didReceiveSpecialData(_ data: Data) {
        print("kkk11")
    }
    func FailedToConnected() {
        self.start = true
        DispatchQueue.main.async {
                   self.dismissloading()
              self.stopSilence()
            
               }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0001) {
            self.connectionDeviceLabel.text =  self.languageFile.getNotConnected(forLanguage:  self.languageCode!)
            self.connectionDeviceLabel.font = UIFont.systemFont(ofSize: 16.0)
            self.connectionDeviceLabel.textColor = .red
            self.dotVariable.timer?.invalidate()
            let printcopyhex = "#FF0000"
            self.dotVariable.timer?.invalidate()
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
        }
        
    }
    
}
