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
            print("KKKK \(self.dotVariable.checkingcopies)  \(copycounterInt)")
            if self.dotVariable.checkingcopies >= copycounterInt
            {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    print("Arifulfff22")
                    //TCPIPCOnnectionManagerForPrint.shared.receiveDataContinuously()
                    self.removeandrefresh()
                    self.dialougeuidismiss()
                }
               
                
               
            }
            else {
                print("Arifulfffggggg")
               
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
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                       
                        
                        self.removeandrefresh()
                        self.dialougeuidismiss()
                    }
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
            print("ffddd_dddddddd")
            print(paperheightTemp)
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
                print("intValue \(intValue)")
                byteArrayOutputStream.write([UInt8(intValue)], maxLength: 1)
  //low
                let lowValue = Int(mainpaperHeight) % 256
                let high_binaryString11 = String(lowValue, radix: 2)
                let padded_high_binaryString11 = String(repeating: "0", count: 8 - high_binaryString11.count) + high_binaryString11
                let intValue11 = Int(padded_high_binaryString11, radix: 2)!
                print("intValue11 \(intValue11)")
                byteArrayOutputStream.write([UInt8(intValue11)], maxLength: 1)
                byteArrayOutputStream.write([0x1B, 0xA0, 0x00], maxLength: 3)
                //
               print(lowValue)
                let mainImageHeight = Int(mergedBitmap.size.height) + 17

                //2025-08-06 by angenl ================
//                var image_height = 1
//                while image_height < mainImageHeight {
//                    byteArrayOutputStream.write([0x1B, 0x2A, 0x01, 0x40, 0x0B], maxLength: 5)
//
//                    var pictureXY = ""
//
//                    var w  = 1
//                    while w < 1441
//                    {
//                        pictureXY = ""
//                        var j =  image_height + 1
//                        while (j < 17 + image_height)
//                        {
//
//                            if j > mainImageHeight {
//                                pictureXY = pictureXY +  "0"
//
//                            } else {
//                                pictureXY += String(self.dotVariable.huiDuColour[w][j])
//                                j = j + 1
//
//                            }
//                            j += 1
//                        }
//                        print(pictureXY)
//                        if pictureXY.count == 8
//                        {
//                            let intValue = Int(pictureXY, radix: 2)!
//                            byteArrayOutputStream.write([UInt8(intValue)], maxLength: 1)
//                            print("KIKIKILO \(intValue)")
//                            w += 1
//                        }
//                        else {
//                            byteArrayOutputStream.write([0x00], maxLength: 1)
//                            print("Ooo")
//                            w += 1
//                        }
//
//
//                    }
//                    Thread.sleep(forTimeInterval: 0.012)
//
//
//                    var pictureXY1 = ""
//
//                    var w1  = 1
//                    while w1 < 1441
//                    {
//                        pictureXY1 = ""
//                        var j1 =  image_height
//                        while (j1 < 16 + image_height)
//                        {
//
//                            if j1 > mainImageHeight {
//                                pictureXY1 = pictureXY1 +  "0"
//
//                            } else {
//                                pictureXY1 += String(self.dotVariable.huiDuColour[w1][j1])
//                                j1 = j1 + 1
//
//                            }
//                            j1 += 1
//                        }
//                        print(pictureXY1)
//                        if pictureXY1.count == 8
//                        {
//                            let intValue = Int(pictureXY1, radix: 2)!
//                            byteArrayOutputStream.write([UInt8(intValue)], maxLength: 1)
//                            print("KIKIKILO \(intValue)")
//                            w1 += 1
//                        }
//                        else {
//                            byteArrayOutputStream.write([0x00], maxLength: 1)
//                            print("Ooo")
//                            w1 += 1
//                        }
//
//
//                    }
//
//                    //last part
//                    byteArrayOutputStream.write([0x1B, 0x4A, 0x10], maxLength: 3)
//                    image_height += 15
//                    var xyz  = mainpaperHeight - 17
//                    if image_height > mainImageHeight - 17 {
//                       var ll = image_height
//                        image_height = ll
//                    }
//                    if image_height  > ((mainImageHeight - 17) + 1)
//                    {
//                        image_height = mainImageHeight + 1000
//                    }
//                    image_height += 1
//
//                }
                // 1. 预处理：将横向连续黑点 >=180 的改为黑白交替
                for j in 1...mainImageHeight {
                    var blackCount = 0
                    var start = -1
                    for w in 1...1440 {
                        if dotVariable.huiDuColour[w][j] == 1 {
                            if blackCount == 0 { start = w }
                            blackCount += 1
                        } else {
                            if blackCount >= 180 {
                                for k in 0..<blackCount {
                                    dotVariable.huiDuColour[start + k][j] = (k % 2 == 0) ? 1 : 0
                                }
                            }
                            blackCount = 0
                        }
                    }
                    if blackCount >= 180 {
                        for k in 0..<blackCount {
                            dotVariable.huiDuColour[start + k][j] = (k % 2 == 0) ? 1 : 0
                        }
                    }
                }

                // 2. 主打印逻辑（带空白行跳过）
                var image_height = 1
                var blankLineCounter = 0

                while image_height < mainImageHeight {
                    var lineBuffer = Data()
                    lineBuffer.append(contentsOf: [0x1B, 0x2A, 0x01, 0x40, 0x0B])
                    //byteArrayOutputStream.write([0x1B, 0x2A, 0x01, 0x40, 0x0B], maxLength: 5)
                    var isLineBlank = true

                    var w = 1
                    while w <= 1440 {
                        var pictureXY = ""
                        var j = image_height + 1
                        while j < image_height + 17 {
                            if j > mainImageHeight {
                                pictureXY += "0"
                            } else {
                                pictureXY += String(dotVariable.huiDuColour[w][j])
                                j += 1
                            }
                            j += 1
                        }
                        if pictureXY.count == 8 {
                            let intValue = Int(pictureXY, radix: 2) ?? 0
                            if intValue != 0 { isLineBlank = false }
                            //byteArrayOutputStream.write([UInt8(intValue)], maxLength: 1)
                            lineBuffer.append(UInt8(intValue))
                        } else {
                            lineBuffer.append(0x00)
                            //byteArrayOutputStream.write([0x00], maxLength: 1)
                        }
                        w += 1
                    }

                    w = 1
                    while w <= 1440 {
                        var pictureXY1 = ""
                        var j1 = image_height
                        while j1 < image_height + 16 {
                            if j1 > mainImageHeight {
                                pictureXY1 += "0"
                            } else {
                                pictureXY1 += String(dotVariable.huiDuColour[w][j1])
                                j1 += 1
                            }
                            j1 += 1
                        }
                        if pictureXY1.count == 8 {
                            let intValue = Int(pictureXY1, radix: 2) ?? 0
                            if intValue != 0 { isLineBlank = false }
                            //byteArrayOutputStream.write([UInt8(intValue)], maxLength: 1)
                            lineBuffer.append(UInt8(intValue))
                        } else {
                            lineBuffer.append(0x00)
                            //byteArrayOutputStream.write([0x00], maxLength: 1)
                        }
                        w += 1
                    }

                    if isLineBlank {
                        blankLineCounter += 1

                    }
                    else
                    {
                        while blankLineCounter > 0 {
                            let step = min(blankLineCounter, 15) // 每次最多跳15行
                            byteArrayOutputStream.write([0x1B, 0x4A, UInt8(0x10 * step)], maxLength: 3)
                            blankLineCounter -= step
                        }
    //
                        lineBuffer.withUnsafeBytes {
                            if let ptr = $0.baseAddress?.assumingMemoryBound(to: UInt8.self) {
                                byteArrayOutputStream.write(ptr, maxLength: lineBuffer.count)
                            }
                        }

                        byteArrayOutputStream.write([0x1B, 0x4A, 0x10], maxLength: 3)
                    }



                    image_height += 15
                    image_height += 1
                }

              //================================================
                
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
//2025-10-04 ble ZIP by angenl==============
    func Angenlsplitdatapartbypart(completion: @escaping ([Data]) -> Void)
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
            print("ffddd_dddddddd")
            print(paperheightTemp)
            self.byteArrayOutputStream.close()
            self.byteArrayOutputStream = OutputStream.toMemory()
            self.printdot(
                        mergedBitmap: self.dotVariable.globalImage!,
                         paperHeight: Double(paperheightTemp), //566
                        direction: Int(self.dotVariable.value_direction)!,
                         totalPrintCommands: 1
                     ) { status, data in
                         if let data = data {

                             print("Callback received - Status: \(self.dotVariable.globalImage), Data Length: \(data.count)")

//                             let chunkSize = 1024*100
//                            var bytesWrittenTotal = 0
//                             data.withUnsafeBytes { bufferPointer in
//                                                let buffer = bufferPointer.bindMemory(to: UInt8.self)
//                                                let totalLength = buffer.count
//                                                var currentIndex = 0
//                                 while currentIndex < totalLength {
//                                         let remainingLength = totalLength - currentIndex
//                                         let chunkLength = min(chunkSize, remainingLength)
//                                         let chunkData = Data(buffer[currentIndex..<currentIndex + chunkLength])
//                                     self.dotVariable.dataChunks.append(chunkData)
//                                          currentIndex += chunkLength
//                                          bytesWrittenTotal += chunkLength
//                                     }
//                                 // Call the completion handler with the data chunks
//                                             completion(self.dotVariable.dataChunks)
//
//                             }
                             let packages = self.splitDataIntoPackages1B2A01(data, maxSize: 5120)

                             completion(packages)
                         } else {
                             print("Callback received - Status: \(status), No data")
                         }
                     }
                     //



    }
    func splitDataIntoPackages1B2A01(_ data: Data, maxSize: Int = 5120) -> [Data] {
        let marker: [UInt8] = [0x1B, 0x2A, 0x01, 0x40, 0x0B]
        var packages: [Data] = []

        let bytes = [UInt8](data)
        var startIndex = 0
        var markerIndices: [Int] = []

        // 找到所有 marker 起点
        for i in 0..<(bytes.count - marker.count + 1) {
            if Array(bytes[i..<i+marker.count]) == marker {
                markerIndices.append(i)
            }
        }

        // 如果第一个包开头不是 marker，先处理第一个包
        var currentStart = 0
        for idx in markerIndices {
            if idx - currentStart >= maxSize {
                let pkg = Data(bytes[currentStart..<idx])
                packages.append(pkg)
                currentStart = idx
            }
        }

        // 最后剩余的也生成包
        if currentStart < bytes.count {
            packages.append(Data(bytes[currentStart..<bytes.count]))
        }

        return packages
    }

//================================
    
}
