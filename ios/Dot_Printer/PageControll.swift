//
//  PageControll.swift
//  Runner
//
//  Created by Tht on 7/14/24.
//

import Foundation
import Foundation
import AVFoundation
import Network

extension DotPrinterFullyViewController{
    
    func sendtoprint(){
        self.beginTask()
        self.playSilence()
        
            let imageProcessor = ImageProcessor()
            var width = Int(self.dotVariable.width)
            var height =  Int(self.dotVariable.height)
            let margindown_value = self.dotVariable.margindown_value
            let marginright_value = self.dotVariable.marginright_value
            let onstract_value =  self.dotVariable.onstract_value
            let targetWidth = 1440
            let allpdfimages: [Data] = self.dotVariable.allpdfimages
            let currentIndex = self.dotVariable.currentIndex
            let languageFile = LanguageFile()
           let languageCode: String? = self.languageCode
            imageProcessor.clickAndCheckConnection( width: width, height: height, margindown_value: margindown_value, marginright_value: marginright_value, onstract_value: onstract_value, allpdfimages: allpdfimages, currentIndex: currentIndex, languageFile: languageFile, languageCode: languageCode) { processedImage,huiDuColour, whiteColour   in
                if let image = processedImage , let huiDu = huiDuColour, let white = whiteColour{
                    self.dotVariable.globalImage = image
                    self.dotVariable.huiDuColour = huiDu
                    self.dotVariable.whiteColour =  white
                   
                            self.splitdatapartbypart { dataChunks in
                                print(dataChunks)
                                self.dotVariable.dataChunks = dataChunks
                                if !self.dotVariable.dataChunks.isEmpty
                                {
                                    self.currentIndex = 0
                                    print("LLLAAA")
                                    if self.currentIndex < self.dotVariable.dataChunks.count
                                    {
                                        
                                        print("KKKK")
                                        let chunkData = self.dotVariable.dataChunks[self.currentIndex]
                                      TCPIPCOnnectionManagerForPrint.shared.sendchunkdata(data: chunkData )
                                        print(chunkData)
                                        
                                    }
                                }
                                
                            
                            
                        
                        
                        
                    }
                  
                    print("LLL \(image)")
                } else {
                  print("error")
                }
            }
        }
}
