//
//  BitmapProcess.swift
//  Runner
//
//  Created by sang on 16/7/24.
//

import Foundation
//
//  Printmanager.swift
//  Runner
//
//  Created by sang on 2/7/24.
//

import Foundation
import UIKit

extension DotPrinterFullyViewController{
    func dialougeuidismiss()
    {
        DispatchQueue.main.async {
            
            self.dismissloading()
        }
    }
    
    
func checkingcopythendismiss()
    {
       
        if let copycounterInt = Int(self.dotVariable.copycounter) {
            self.dotVariable.checkingcopies =  self.dotVariable.checkingcopies + 1
            if self.dotVariable.checkingcopies >= copycounterInt
            {
                self.removeandrefresh()
                self.dialougeuidismiss()
            }
            else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.processsecond()
                   self.gotonextimageAndProcess()
                }
               
            }
        } else {
            print("Conversion failed")
        }
    }
   
    func singleAndmultiple()
    {
        if (self.dotVariable.allpdfimages.count == 1)
        {
            self.checkingcopythendismiss()
        }
        else  {
            self.checkingcopythendismissinmultiple()
        }
    }
    func checkingcopythendismissinmultiple()
        {
           
            if let copycounterInt = Int(self.getCopiesTextField.text!)
            {
                var int_totalcopy = copycounterInt * Int(self.dotVariable.allpdfimages.count)
                self.dotVariable.checkingcopies = self.dotVariable.checkingcopies + 1
                if self.dotVariable.checkingcopies >= int_totalcopy
                {
                    self.removeandrefresh()
                    self.dialougeuidismiss()
                }
                else {
                    print("checkingcopies \( self.dotVariable.checkingcopies)")
                    
            var changeindex = self.dotVariable.checkingcopies % copycounterInt
                    if changeindex == 0 {
                   DispatchQueue.main.asyncAfter(deadline: .now() + 1.0)
                        {
                            self.dotVariable.currentIndex = self.dotVariable.currentIndex + 1
                            self.processsecond()
                            self.gotonextimageAndProcess()
                        }
                    } else {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            self.processsecond()
                            self.gotonextimageAndProcess() }
                    }
                }
            }
           /*
            if let copycounterInt = Int(self.getCopiesTextField.text!) {
                self.dotVariable.checkingcopies =  self.dotVariable.checkingcopies + 1
                if self.dotVariable.checkingcopies >= copycounterInt
                {
                    self.dotVariable.checkingcopies = 0
                    self.dotVariable.currentIndex = self.dotVariable.currentIndex + 1
                    if self.dotVariable.currentIndex == self.dotVariable.allpdfimages.count
                    {
                        self.removeandrefresh()
                        self.dialougeuidismiss()
                    }
                    else {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                            self.processsecond()
                           self.gotonextimageAndProcess()
                        }
                       
                    }
                    
                    
                }
                else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                        self.processsecond()
                       self.gotonextimageAndProcess()
                    }
                   
                }
            } else {
                print("Conversion failed")
            }
            */
           
        }
    
   
    func gotonextimageAndProcess(){
        self.dotVariable.onstract_value = self.contractConnectionStatusLabel.text!
        self.dotVariable.marginright_value = self.marginRightTextField.text!
        self.dotVariable.margindown_value = self.marginDownTextField.text!
        let key = "deviceuuiddot"
      

        if let targetip = retrieveTextFromUserDefaults(key: key) {
            self.dotVariable.targetip = targetip
            self.getipthenprocessimage()
        }
        
    }
    
   
    func splitdatapartbypart(completion: @escaping ([Data]) -> Void)
    {
        
        var paperheightTemp = Int(self.dotVariable.paper_size)
            if  (Int((self.dotVariable.globalImage?.size.height)!) <=   paperheightTemp)
            {
                var temp = paperheightTemp
                paperheightTemp = temp
            }
            else {
            var temp = Int((self.dotVariable.globalImage?.size.height)!) + 20
                paperheightTemp = temp
            }
            self.printdot(
                        mergedBitmap: self.dotVariable.globalImage!,
                         paperHeight: Double(paperheightTemp), //566
                        direction: Int(self.dotVariable.value_direction)!,
                         totalPrintCommands: 1
                     ) { status, data in
                         if let data = data {
                            
                             print("Callback received - Status: \(self.dotVariable.globalImage), Data Length: \(data.count)")
                            
                             let chunkSize = 1024
                            var bytesWrittenTotal = 0
                             data.withUnsafeBytes { bufferPointer in
                                                let buffer = bufferPointer.bindMemory(to: UInt8.self)
                                                let totalLength = buffer.count
                                                var currentIndex = 0
                                 while currentIndex < totalLength {
                                         let remainingLength = totalLength - currentIndex
                                         let chunkLength = min(chunkSize, remainingLength)
                                         let chunkData = Data(buffer[currentIndex..<currentIndex + chunkLength])
                                     self.dotVariable.dataChunks.append(chunkData)
                                          currentIndex += chunkLength
                                          bytesWrittenTotal += chunkLength
                                     }
                                 // Call the completion handler with the data chunks
                                             completion(self.dotVariable.dataChunks)
                                        
                             }
                            
                             
                             
                         } else {
                             print("Callback received - Status: \(status), No data")
                         }
                     }
                     //
             
        
        
    }
    
    
   
    func printdot(mergedBitmap: UIImage, paperHeight: Double, direction: Int, totalPrintCommands: Int, callback: ((String, Data?) -> Void)?) {
        
        var copiesPrinted = 0
        for i in 0..<1 {
            copiesPrinted += 1
            
         
            byteArrayOutputStream.open()
            do {
                var single = direction == 1 ? 0x01 : 0x00
                // Define commands and their corresponding StartInt values
                let commands: [UInt8] = [
                    0x1B, 0x01, 0x40, 0x53, 0x4D, 0x38, 0x38, 0x30,
                    0x0A,
                    0xFF, 0xFF, 0x0A, 0x0A, 0x1B, 0x55, UInt8(single), 0x1B, 0x89
                ]
                for command in commands {
                    byteArrayOutputStream.write([command], maxLength: 1)
                }
                
                var mainpaperHeight = paperHeight
                let main_paperint = Int(mainpaperHeight)
                let high_value = main_paperint / 256
                let high_binaryString = String(high_value, radix: 2)
                let padded_high_binaryString = String(repeating: "0", count: 8 - high_binaryString.count) + high_binaryString
                
                let intValue = Int(padded_high_binaryString, radix: 2)!
                byteArrayOutputStream.write([UInt8(intValue)], maxLength: 1)
  //low
                let lowValue = Int(mainpaperHeight) % 256
                let high_binaryString11 = String(lowValue, radix: 2)
                let padded_high_binaryString11 = String(repeating: "0", count: 8 - high_binaryString11.count) + high_binaryString11
                let intValue11 = Int(padded_high_binaryString11, radix: 2)!
                byteArrayOutputStream.write([UInt8(intValue11)], maxLength: 1)
                byteArrayOutputStream.write([0x1B, 0xA0, 0x00], maxLength: 3)
                //
               print(lowValue)
                let mainImageHeight = Int(mergedBitmap.size.height) + 17
               
                var image_height = 1
                while image_height < mainImageHeight {
                    byteArrayOutputStream.write([0x1B, 0x2A, 0x01, 0x40, 0x0B], maxLength: 5)
                    
                    var pictureXY = ""
                   
                    var w  = 1
                    while w < 1441
                    {
                        pictureXY = ""
                        var j =  image_height + 1
                        while (j < 17 + image_height)
                        {
                            
                            if j > mainImageHeight {
                                pictureXY = pictureXY +  "0"
                                
                            } else {
                                pictureXY += String(self.dotVariable.huiDuColour[w][j])
                                j = j + 1
                                
                            }
                            j += 1
                        }
                        print(pictureXY)
                        if pictureXY.count == 8
                        {
                            let intValue = Int(pictureXY, radix: 2)!
                            byteArrayOutputStream.write([UInt8(intValue)], maxLength: 1)
                            print("KIKIKILO \(intValue)")
                            w += 1
                        }
                        else {
                            byteArrayOutputStream.write([0x00], maxLength: 1)
                            print("Ooo")
                            w += 1
                        }
                        
                        
                    }
                    Thread.sleep(forTimeInterval: 0.012)
                        
                    
                    var pictureXY1 = ""
                   
                    var w1  = 1
                    while w1 < 1441
                    {
                        pictureXY1 = ""
                        var j1 =  image_height
                        while (j1 < 16 + image_height)
                        {
                            
                            if j1 > mainImageHeight {
                                pictureXY1 = pictureXY1 +  "0"
                                
                            } else {
                                pictureXY1 += String(self.dotVariable.huiDuColour[w1][j1])
                                j1 = j1 + 1
                                
                            }
                            j1 += 1
                        }
                        print(pictureXY1)
                        if pictureXY1.count == 8
                        {
                            let intValue = Int(pictureXY1, radix: 2)!
                            byteArrayOutputStream.write([UInt8(intValue)], maxLength: 1)
                            print("KIKIKILO \(intValue)")
                            w1 += 1
                        }
                        else {
                            byteArrayOutputStream.write([0x00], maxLength: 1)
                            print("Ooo")
                            w1 += 1
                        }
                        
                        
                    }
                   
                    //last part
                    byteArrayOutputStream.write([0x1B, 0x4A, 0x10], maxLength: 3)
                    image_height += 15
                    var xyz  = mainpaperHeight - 17
                    if image_height > mainImageHeight - 17 {
                       var ll = image_height
                        image_height = ll
                    }
                    if image_height  > ((mainImageHeight - 17) + 1)
                    {
                        image_height = mainImageHeight + 1000
                    }
                    image_height += 1
                    
                }
               
              
                
                let downCommand: [UInt8] = [0x0A, 0x1D, 0x56, 0x57]
                for command in downCommand {
                    byteArrayOutputStream.write([command], maxLength: 1)
                }

                guard let data = byteArrayOutputStream.property(forKey: .dataWrittenToMemoryStreamKey) as? Data else {
                    throw NSError(domain: "OutputStreamError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to get data from OutputStream"])
                }
                let byteArray: [UInt8] = Array(data)
                let hexString = byteArray.map { String(format: "%02x", $0) }.joined()
                //print("Byte array in hex: \(byteArray)")
                // Call the callback with the data
                callback?("Success", data)
            } catch {
                print("Error: \(error.localizedDescription)")
                callback?("Broken", nil)
            }
        }
       
    }

    
}
