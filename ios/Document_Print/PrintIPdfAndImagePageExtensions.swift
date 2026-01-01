//
//  PrintIPdfAndImagePageExtensions.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import Foundation
//
//  PrintIPdfAndImagePageExtensions.swift
//  Runner
//
//  Created by sang on 8/2/24.
//

import Foundation
import UIKit
import UIKit
import CoreBluetooth
import UIKit
import CoreBluetooth
import UIKit
import SPIndicator
import SVProgressHUD
import DataCompression
import UIKit
import Combine

extension PDFFullViewController{
    
    func AllImages(peripheral: CBPeripheral, characteristic: CBCharacteristic){
        
       
        let imageWidth: CGFloat = CGFloat(Int(imageWidth!))
        let imageHeight: CGFloat = CGFloat(Int(imageHeight!))
        var checking: Int? = 0
        for var currentIndex in 0..<allpdfimages.count {
            if let retrievedPrinterSpeedValue = retrieveTextFromUserDefaults(key: "print_zero") {
               //if
                if let mm = Int(retrievedPrinterSpeedValue)
                {
                    
                    if allpdfimages.indices.contains(currentIndex) {
                    
                        let originalImage = convertDataToRotatedImage( allpdfimages[currentIndex])
                        let newSize = CGSize(width: imageWidth, height: imageHeight)
                       
                        UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)

                        UIColor.white.setFill()
                        UIRectFill(CGRect(origin: .zero, size: newSize))

                        originalImage?.draw(in: CGRect(origin: .zero, size: newSize))
                        

                        if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                            UIGraphicsEndImageContext()
                            let width = newImage.size.width
                                let height = newImage.size.height
                            print("kkkkgk")
                            print("mmmm\(mm)")
                       
                           
                            if (mm == 0 )
                            {
                                print("mmmmmmmmmmm")
                                var copy_String = countTextField.text
                                var checkdatacount = 0
                               
                                    
                                    
                                        
                                        
                                      
                                        print("oooooo")
                                        if ( isChecked == true)
                                        {
                                            
                                           
                                            if(self.isChecked_plus == true)
                                            {
                                                compressPrint__22(with: colorEffect(newImage) ?? newImage,peripheral: peripheral,characteristic: characteristic)
                                            }
                                            else if  (self.isChecked_plus == false)
                                            {
                                                printConvertinCPCL(with: colorEffect(newImage) ?? newImage,peripheral: peripheral,characteristic: characteristic)
                                            }
                                        }
                                        else{
                                           // covertToGrayScalezAngen_cpcl55(with:  newImage,cph: cph_loop,charch: charch_loop,speed: 3,density: 4,copy: 4)
                                            if(self.isChecked_plus == true)
                                            {
                                                compressPrint__22(with: colorEffect(newImage) ?? newImage,peripheral: peripheral,characteristic: characteristic)
                                            }
                                            else if  (self.isChecked_plus == false)
                                            {
                                                printConvertinCPCL(with: colorEffect(newImage) ?? newImage,peripheral: peripheral,characteristic: characteristic)
                                            }
                                            
                                        }
                                       
                                       
                                        var kk:Int = mm + 1
                                        var zero = String(kk)
                                        saveTextToUserDefaults(text: zero, key: "print_zero")
                                       
                                        
                                        
                                    
                                  
                                    
                                
                                
                            }
                            else if (mm <= allpdfimages.count){
                                print("MU\(mm)")
                                print(allpdfimages.count)
                                
                             
                                var checkdatacount = 0
                                var copy_String = countTextField.text
                                
                                        
                                        
                                      
                                        if ( isChecked == true)
                                        {
                                            //covertToGrayScalezAngen_cpcl55(with: convertGreyImgByFloyd(newImage) ?? newImage,cph: cph_loop,charch: charch_loop,speed: 3,density: 4,copy: 4)
                                            if(self.isChecked_plus == true)
                                            {
                                                compressPrint__22(with: colorEffect(newImage) ?? newImage,peripheral: peripheral,characteristic: characteristic)
                                            }
                                            else if  (self.isChecked_plus == false)
                                            {
                                                printConvertinCPCL(with: colorEffect(newImage) ?? newImage,peripheral: peripheral,characteristic: characteristic)
                                            }
                                        }
                                        else{
                                           
                                            if(self.isChecked_plus == true)
                                            {
                                                compressPrint__22(with: colorEffect(newImage) ?? newImage,peripheral: peripheral,characteristic: characteristic)
                                            }
                                            else if  (self.isChecked_plus == false)
                                            {
                                                printConvertinCPCL(with: colorEffect(newImage) ?? newImage,peripheral: peripheral,characteristic: characteristic)
                                            }
                                            
                                        }
                                        
                                        print("Conrrr")
                                       
                                        var kk:Int = mm + 1
                                        var zero = String(kk)
                                        saveTextToUserDefaults(text: zero, key: "print_zero")
                                        
                                        
                                    
                                    
                               
                                    
                                
                            
                                
                            }
                           
                            
                           // print("LLLLLL")
                           
                            
                        }
                    }
                }
                }
                //elseelse
                
            }
           
       
    }
    
}
