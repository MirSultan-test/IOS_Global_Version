//
//  BitmapExtensions.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import Foundation
//
//  BitmapExtensions.swift
//  Runner
//
//  Created by sang on 8/2/24.
//

import Foundation
extension PDFFullViewController{
    func colorEffect(_ img: UIImage) -> UIImage? {
         // Assuming PrintContrast is a global variable or defined elsewhere

   
        
        guard let cgImage = img.cgImage else {
                return nil
            }

            let width = cgImage.width
            let height = cgImage.height

            var pixels = [UInt32](repeating: 0, count: width * height)
            var gray = [Int](repeating: 0, count: width * height)

            guard let context = CGContext(data: &pixels,
                                          width: width,
                                          height: height,
                                          bitsPerComponent: 8,
                                          bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
                return nil
            }

            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

            for i in 0..<height {
                for j in 0..<width {
                    let index = width * i + j
                    let color = pixels[index]
                    let red = Int((color >> 16) & 0xFF)
                    let green = Int((color >> 8) & 0xFF)
                    let blue = Int(color & 0xFF)
                    let brightness = Int(Double(red) * 0.3 + Double(green) * 0.59 + Double(blue) * 0.11)
                    gray[index] = brightness
                }
            }

            var e = 0

            for i in 0..<height {
                for j in 0..<width {
                    let g = gray[width * i + j]
                    if g >= 128 {
                        pixels[width * i + j] = 0xFFFFFFFF
                        e = g - 255
                    } else {
                        pixels[width * i + j] = 0xFF000000
                        e = g - 0
                    }

                    if j < width - 1 && i < height - 1 {
                        gray[width * i + j + 1] += 3 * e / 8
                        gray[width * (i + 1) + j] += 3 * e / 8
                        gray[width * (i + 1) + j + 1] += e / 4
                    } else if j == width - 1 && i < height - 1 {
                        gray[width * (i + 1) + j] += 3 * e / 8
                    } else if j < width - 1 && i == height - 1 {
                        gray[width * i + j + 1] += e / 4
                    }
                }
            }

            guard let cgResult = context.makeImage() else {
                return nil
            }

            let resultImage = UIImage(cgImage: cgResult)
            return resultImage
    }
}
