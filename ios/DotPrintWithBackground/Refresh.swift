//
//  Refresh.swift
//  Runner
//
//  Created by Tht on 7/16/24.
//

import Foundation
//
//  Refresh.swift
//  Runner
//
//  Created by Tht on 7/14/24.
//

import Foundation
extension DotPrinterFullyViewController{
    func dismiss()
    {
        self.dotVariable.allpdfimages.removeAll()
        self.dismiss(animated: true, completion: nil)
    }
    func removeandrefresh(){
        self.start = false
       
        self.dotVariable.checkingcopies = 0
        
       
       if   !self.dotVariable.dataChunks.isEmpty
        {
           self.dotVariable.dataChunks.removeAll()
       }
        self.dotVariable.buffer_amoount =  0
        
        if   !self.dotVariable.huiDuColour.isEmpty
         {
            self.dotVariable.huiDuColour.removeAll()
        }
        if   !self.dotVariable.whiteColour.isEmpty
         {
            self.dotVariable.whiteColour.removeAll()
        }
        self.dotVariable.globalImage = nil
        self.byteArrayOutputStream.close()
        self.byteArrayOutputStream = OutputStream.toMemory()
        
        self.dotVariable.currentIndex = 0
        self.dotVariable.copycounter = "0"
        self.dotVariable.isConnected = false
        
        
    }
    func processsecond(){
       
       if   !self.dotVariable.dataChunks.isEmpty
        {
           self.dotVariable.dataChunks.removeAll()
       }
        self.dotVariable.buffer_amoount =  0
        
        if   !self.dotVariable.huiDuColour.isEmpty
         {
            self.dotVariable.huiDuColour.removeAll()
        }
        if   !self.dotVariable.whiteColour.isEmpty
         {
            self.dotVariable.whiteColour.removeAll()
        }
        self.dotVariable.globalImage = nil
        self.byteArrayOutputStream.close()
        self.byteArrayOutputStream = OutputStream.toMemory()
        //self.dotVariable.copycounter = "0
    }
}
