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
        if (self.dotVariable.allpdfimages.count == 1)
        {
            self.checkingcopythendismiss()
        }
        else  {
            self.checkingcopythendismissinmultiple()
        }
    }
    
    func senddata(connection: NWConnection?) {
               self.connection = connection
                TCPIPCOnnectionManagerForPrint.shared.sendDataAndGetData()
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
}
