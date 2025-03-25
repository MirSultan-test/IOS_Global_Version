//
//  PrintWithCompressExtensions.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import Foundation
//
//  PrintWithCompressExtensions.swift
//  Runner
//
//  Created by sang on 8/2/24.
//

import Foundation
import CoreBluetooth
extension PDFFullViewController{
    func compressPrint__22(with image: UIImage,peripheral: CBPeripheral, characteristic: CBCharacteristic) -> Data? {
        print("WittCompress")
        if let presentedAlert = self.presentedViewController as? UIAlertController {
                    // An alert controller is currently presented
                    print("Alert controller is presented")
                    presentedAlert.dismiss(animated: true, completion: nil)
                } else {
                    // No alert controller is currently presented
                    print("No alert controller is presented")
                }
        
 
        let width = imageWidth!//Int(image.size.width)
        let height = imageHeight!//Int(image.size.height)
       // print("Bitmap Height : \(height)")
       // print("Bitmap width : \(width)")
               var pixels = [UInt32](repeating: 0, count: width * height)
               
               let colorSpace = CGColorSpaceCreateDeviceRGB()
               guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else {
                   return nil
               }
        context.setFillColor(UIColor.white.cgColor)
        context.fill(CGRect(origin: .zero, size: CGSize(width: width, height: height)))
        // Calculate the centered origin for drawing the image
            let originX = (width - imageWidth!) / 2
            let originY = (height - imageHeight!) / 2
            
               
        context.draw(image.cgImage!, in: CGRect(x: originX, y: originY, width: Int(imageWidth!), height: Int(imageHeight!)))
               
               var tt = 1
                 var bw = 0
                 var bytes = [UInt8](repeating: 0, count: width / 8 * height)
                var p = [Int](repeating: 0, count: 8)
                
         for y in 0..<height {
             for x in 0..<(width / 8) {
                 for z in 0..<8 {
                     let rgbaPixel = pixels[y * width + x * 8 + z]
                     
                     let red = (rgbaPixel >> 16) & 0xFF
                     let green = (rgbaPixel >> 8) & 0xFF
                     let blue = rgbaPixel & 0xFF
                     let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue)
                     let adjustedGray = 2.0 * (gray - 0.5) + 0.5
                     if var color_detec = Double(selectContrastLabel.text!)
                     {
                         
                         if gray >= color_detec {
                             p[z] = 0
                             //print("get128")
                         } else {
                             p[z] = 1
                            // print("getless")
                         }
                     }
                     else{
                       //  print("Failed")
                     }
                     
                 }
                 
                 let value = p[0] * 128 + p[1] * 64 + p[2] * 32 + p[3] * 16 + p[4] * 8 + p[5] * 4 + p[6] * 2 + p[7]
                 bytes[bw] = UInt8(value)
                 bw += 1
             }
         }
        
        
       

        var  densityParameter = 1
        let density_string = valueLabel.text
        //let densityNow = Int(density_string)
        let t_line1 = "! 0 200 200 \(height) 1 \r\n"
        let t_line2 = "PW \(width)\r\n"
        //let t_line3 = "DENSITY \(densityParameter)\r\n"
        var  t_line3 = "DENSITY \(densityParameter)\r\n"
        
        if var density_now = Int(density_string!)
        {
             //density_now = density_now * 5
            densityParameter = density_now
            t_line3 = "DENSITY \(densityParameter)\r\n"
            
        }
        else{
            densityParameter = 18
            t_line3 = "DENSITY \(densityParameter)\r\n"
        }
         
           //speed
        var  speedParameter = 1
        let speed_string = speedTextField.text
        
        var  t_line4 = "SPEED \(speedParameter)\r\n"
        
        if var speed_now  = Int(speed_string!)
        {
            speedParameter = speed_now
            t_line4 = "SPEED \(speedParameter)\r\n"
            
        }
        else{
            speedParameter = 1
            t_line4 = "SPEED \(speedParameter)\r\n"
        }
        
        //speed
        
        
        let t_line5 = "CG \(width/8) \(height) "
        let t_line6 = "0 0 "
     

        let cpclCommands = t_line1 + t_line2 + t_line3 + t_line4 + t_line5 + t_line6

        let imageData = Data(bytes: &bytes, count: bytes.count)
       // print(imageData)

        var cpclData = cpclCommands.data(using: .utf8)!

        cpclData.append(imageData)

        cpclData.append(0x0A);
        cpclData.append(0x50)
        cpclData.append(0x52)
        cpclData.append(0x20)
        cpclData.append(0x30)
        cpclData.append(0x0A)
        cpclData.append(0x46)
        cpclData.append(0x4F)
        cpclData.append(0x52)

        cpclData.append(0x4D)
        cpclData.append(0x0A)

        cpclData.append(0x50)
        cpclData.append(0x52)

        cpclData.append(0x49)
        cpclData.append(0x4E)

        cpclData.append(0x54)
        cpclData.append(0x0A)
        
        var uint8Array22 = [UInt8](cpclData)
       
        
        //compress
        //testing
       
             print("PLus")
             //spilt data
             let spiltdataSize  = 1024 * 5
             let totalSplit  = (cpclData.count + spiltdataSize - 1) / spiltdataSize
             
             var spiltParts: [Data] = []
             for i in 0..<totalSplit {
                 let startIndex = i * spiltdataSize
                 let endIndex = min((i + 1) * spiltdataSize, cpclData.count)
                 let chunk = cpclData.subdata(in: startIndex..<endIndex)
                 spiltParts.append(chunk)
             }
             var compressedPrintDataArrary : [UInt8] = []
             //spilt compression
             for j in 0..<totalSplit
             {
                 let raw: Data! = spiltParts[j]
                 let gzipped: Data! = raw.zip()
                 
                
                 
                 var compressedDataArray : [UInt8] = []

                 var uint8Array = [UInt8](gzipped)
                 let newValues: [UInt8] = [120,156]

                 // Check if there are at least two elements in uint8Array
                 if uint8Array.count >= 2 {
                     // Replace the first two values with new values
                     uint8Array[0] = newValues[0]
                     uint8Array[1] = newValues[1]
                 } else {
                     // Handle the case where uint8Array doesn't have enough elements
                     print("Error: Not enough elements in uint8Array.")
                 }
                 
                 let outputStreamSizeInBytesx = gzipped.count
                 let highByte = (outputStreamSizeInBytesx >> 8) & 0xFF
                 let lowByte = outputStreamSizeInBytesx & 0xFF
                 //add high and low bytes
                
                 compressedDataArray.append(contentsOf: [0x41, 0x4E])
                 compressedDataArray.append(contentsOf: [0x47, 0x45, 0x4E, 0x4C])
                 compressedDataArray.append(UInt8(highByte))
                 compressedDataArray.append(UInt8(lowByte))
                 
                 let dataFromUInt8Array = Data(uint8Array)
                 
                 var fulldataDataArray = [UInt8](repeating: 0, count: dataFromUInt8Array.count)
                 dataFromUInt8Array.copyBytes(to: &fulldataDataArray, count: dataFromUInt8Array.count)
                 //full data ready
                 compressedPrintDataArrary.append(contentsOf: compressedDataArray)
                 compressedPrintDataArrary.append(contentsOf: fulldataDataArray)
                 //send data to printer
                 var lastData = j + 1
                 if(lastData == totalSplit )
                 {
                     compressedPrintDataArrary.append(contentsOf: [0x41])
                 }
                 
                 var  chunkSize = 182 // Specify the chunk size (adjust as needed)
                 var offset = 0
               offset = 0
               chunkSize = 182
               offset = 0
              
             
               let compressedPrintData = Data(compressedPrintDataArrary)
             
                 //bluetoothViewModel.printPrinterCommandWitBitmapPrintCompress(compressedPrintData)
              
                 //
                 var angenl_Count = 0
                                                 var copy_String = countTextField.text
                                                 var totaldatasend: Int = cpclData.count
                 for _ in 0..<1
                 {
                     
                     offset = 0
                     chunkSize = 182
                     while offset < compressedPrintData.count {
                                                              let chunkLength = min(compressedPrintData.count - offset, chunkSize)
                                                              let chunkData = compressedPrintData.subdata(in: offset..<offset + chunkLength)
                                                              
                                                            
                                                              
                                                              peripheral.writeValue(chunkData, for: characteristic, type: .withoutResponse)
                                                              offset += chunkLength
                                                              angenl_Count = angenl_Count + 1
                         print("Chunk \(chunkData)")
                                                              Thread.sleep(forTimeInterval: 0.040)
                                                             
                                                                  
                                                          }
                                                         
                                                            
                 }
                 
                 compressedPrintDataArrary.removeAll()
                 
                
                 
             
         }
      
     
       
    
   
         
          
        
  

        return cpclData
        
           }
}
