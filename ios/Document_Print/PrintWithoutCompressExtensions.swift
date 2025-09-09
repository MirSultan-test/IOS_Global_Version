//
//  PrintWithoutCompressExtensions.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import Foundation
//
//  PrintWithoutCompressExtensions.swift
//  Runner
//
//  Created by sang on 8/2/24.
//

import Foundation
import CoreBluetooth
extension PDFFullViewController{
    func printConvertinCPCL(with image: UIImage,peripheral: CBPeripheral, characteristic: CBCharacteristic) -> Data? {
         
        if let presentedAlert = self.presentedViewController as? UIAlertController {
                    // An alert controller is currently presented
                    print("Alert controller is presented")
                    presentedAlert.dismiss(animated: true, completion: nil)
                } else {
                    // No alert controller is currently presented
                    print("No alert controller is presented")
                }
  
        do {
            //do while
            
                   let width = imageWidth!//Int(image.size.width)
                   let height = imageHeight!//Int(image.size.height)
                   print("Bitmap Height : \(imageWidth)")
                   print("Bitmap width : \(imageHeight)")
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
                   
                   let t_line1 = "! 0 200 200 \(height) 1 \r\n"
                   let t_line2 = "PW \(width)\r\n"
                   
                   var  t_line3 = "DENSITY \(densityParameter)\r\n"
                   
                   if var density_now = Int(density_string!)
                   {
                        
                       densityParameter = density_now
                       t_line3 = "DENSITY \(densityParameter)\r\n"
                       
                   }
                   else{
                       densityParameter = 18
                       t_line3 = "DENSITY \(densityParameter)\r\n"
                   }
                    
                     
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
                   
                  
                   
                   
                   let t_line5 = "CG \(width/8) \(height) "
                   let t_line6 = "0 0 "
                

                   let cpclCommands = t_line1 + t_line2 + t_line3 + t_line4 + t_line5 + t_line6

                   let imageData = Data(bytes: &bytes, count: bytes.count)
                  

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
                  print(cpclData)
            let copyString = countTextField.text
            var  chunkSize = 182 // Specify the chunk size (adjust as needed)
            var offset = 0
            var angenl_Count = 0
            let dispatchQueue = DispatchQueue(label: "com.grozziie.printer", qos: .background, attributes: .concurrent)
           if let howmuchcopy = Int(copyString!)
            {
               for _ in 0..<howmuchcopy {
                   chunkSize = 182
                   offset = 0
                  angenl_Count = 0
                   Thread.sleep(forTimeInterval: 3.0)
                  
                   print("OOIO")
                   while offset < cpclData.count {
                       let chunkLength = min(cpclData.count - offset, chunkSize)
                       let chunkData = cpclData.subdata(in: offset..<offset + chunkLength)

                      
                           peripheral.writeValue(chunkData, for: characteristic, type: .withoutResponse)
                       

                       offset += chunkLength
                       print("Chunk : \(chunkLength)")
                       angenl_Count = angenl_Count + 1
                       print(angenl_Count)
                     
                       
                       if (angenl_Count > 50 && angenl_Count <= 100)
                       {
                           Thread.sleep(forTimeInterval: 0.025) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else if (angenl_Count > 100 && angenl_Count <= 150)
                       {
                           Thread.sleep(forTimeInterval: 0.027) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       
                       else if (angenl_Count > 150 && angenl_Count <= 200)
                       {
                           Thread.sleep(forTimeInterval: 0.030) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else if (angenl_Count > 200 && angenl_Count <= 250)
                       {
                           Thread.sleep(forTimeInterval: 0.033) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                        
                       else if (angenl_Count > 250 && angenl_Count <= 300)
                       {
                           Thread.sleep(forTimeInterval: 0.035) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                        
                       else if (angenl_Count > 300 && angenl_Count <= 350)
                       {
                           Thread.sleep(forTimeInterval: 0.037) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else if (angenl_Count > 350 && angenl_Count <= 400)
                       {
                           Thread.sleep(forTimeInterval: 0.040) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else if (angenl_Count > 400 && angenl_Count <= 450)
                       {
                           Thread.sleep(forTimeInterval: 0.043) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else if (angenl_Count > 450 && angenl_Count <= 500)
                       {
                           Thread.sleep(forTimeInterval: 0.045) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else if (angenl_Count > 500 && angenl_Count <= 550)
                       {
                           Thread.sleep(forTimeInterval: 0.047) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else if (angenl_Count > 550 && angenl_Count <= 600)
                       {
                           Thread.sleep(forTimeInterval: 0.050) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else if (angenl_Count > 600)
                       {
                           Thread.sleep(forTimeInterval: 0.050) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                       else
                       {
                           Thread.sleep(forTimeInterval: 0.020) // Reduced delay to 0.005 seconds (5 milliseconds)
                       }
                   }
                   Thread.sleep(forTimeInterval: 2.0)
                   
               }
           }
            
        
            
     
             

                   return cpclData
            //do while
            
        } catch let error {
                // Handle generic errors
                print("Error: \(error)")
                return nil
            }
         
            }
}
