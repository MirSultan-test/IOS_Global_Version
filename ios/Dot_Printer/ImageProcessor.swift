import UIKit
import SPIndicator

class ImageProcessor {
    var targetip: String = ""
    var globalImage: UIImage?
    var huiDuColour: [[Int]] = []
    var whiteColour: [[Int]] = []
   
    
    func clickAndCheckConnection(width: Int, height: Int, margindown_value: String, marginright_value: String, onstract_value: String, allpdfimages: [Data], currentIndex: Int, languageFile: LanguageFile, languageCode: String?, callback: @escaping (UIImage?, [[Int]]?, [[Int]]?) -> Void) {
           var widthDotsPerMM = Double(width)
           var heightDotsPerMM = Double(height)
           widthDotsPerMM = Double(Int(widthDotsPerMM))
           heightDotsPerMM = Double(Int(heightDotsPerMM))
           let fixedWidth: CGFloat = CGFloat(widthDotsPerMM)
           let fixedHeight: CGFloat = CGFloat(heightDotsPerMM)
           self.huiDuColour.removeAll()
           self.whiteColour.removeAll()
        var defaultWidth = 7.0936;
            var defaultHeight = 5.6693;
        
           
           if let image = dataToImage(data: allpdfimages[currentIndex], width: fixedWidth, height: fixedHeight) {
               let targetWidth = 1440
               if let newImage = fillBitmapWithWhite(bitmap: image, targetWidth: targetWidth)  {
                   let mergeValue = Double(margindown_value)! * defaultHeight
                   let valuetopandBottom = Int(mergeValue)
                   print("valuetopandBottom \(valuetopandBottom)")
                   if let newImage_1 = fillupMarginTopAndBottom(image: newImage, mergeValue: valuetopandBottom) {
                       let marginLeftAndRight = Double(marginright_value)! * defaultHeight
                       let valuetopandBottom_2 = Int(marginLeftAndRight)
                       if let newImage_2 =  fillupMarginLeftAndRight(image: newImage_1, marginLeftAndRight: valuetopandBottom_2) {
                           
                           let contrastValue = Int(onstract_value)!
                           let imagekk = newImage_2
                           self.globalImage = imagekk
                           
                           if let grayArrayList = bitmapToRGBbyteWIFI1(imagekk, constractValue: contrastValue) {
                               DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                   callback(self.globalImage, self.huiDuColour, self.whiteColour)
                               }
                               print(self.globalImage as Any)
                           } else {
                               print("Failed to convert image to grayscale")
                               callback(nil, nil, nil)
                           }
                       }
                   }
               }
           } else {
               SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
               callback(nil, nil, nil)
           }
       }
    //
    
    func dataToImage(data: Data, width: CGFloat, height: CGFloat) -> UIImage? {
        guard width > 0, height > 0 else {
            print("Error: Invalid image size")
            return nil
        }

        if let image = UIImage(data: data) {
            return image.resized(to: CGSize(width: width, height: height))
        }
        return nil
    }
    func fillBitmapWithWhite(bitmap: UIImage, targetWidth: Int) -> UIImage? {
        let width = Int(bitmap.size.width)
        let height = Int(bitmap.size.height)
      
        UIGraphicsBeginImageContextWithOptions(CGSize(width: targetWidth, height: height), true, 0.0)
        guard let context = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        context.setFillColor(UIColor.white.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: targetWidth, height: height))
        bitmap.draw(at: CGPoint(x: 0, y: 0))
        let newBitmap = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newBitmap
    }
    func fillupMarginTopAndBottom(image: UIImage, mergeValue: Int) -> UIImage? {
        let newWidth = Int(image.size.width)
        let newHeight = Int(image.size.height) + mergeValue
        UIGraphicsBeginImageContextWithOptions(CGSize(width: newWidth, height: newHeight), true, 0.0)
        guard let context = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }
        context.setFillColor(UIColor.white.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: newWidth, height: newHeight))
        image.draw(at: CGPoint(x: 0, y: max(mergeValue, 0)))
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage
    }
    func fillupMarginLeftAndRight(image: UIImage, marginLeftAndRight: Int) -> UIImage? {
        var newImage: UIImage? = nil
        let originalWidth = Int(image.size.width)
        let originalHeight = Int(image.size.height)
        if marginLeftAndRight >= 0 {
            let newWidth = originalWidth
            let newHeight = originalHeight
            UIGraphicsBeginImageContextWithOptions(CGSize(width: newWidth, height: newHeight), true, 0.0)
            guard let context = UIGraphicsGetCurrentContext() else {
                UIGraphicsEndImageContext()
                return nil
            }
            context.setFillColor(UIColor.white.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: newWidth, height: newHeight))
            image.draw(at: CGPoint(x: marginLeftAndRight, y: 0))
            newImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
        } else {
            let newWidth = originalWidth + marginLeftAndRight
            let newHeight = originalHeight
            UIGraphicsBeginImageContextWithOptions(CGSize(width: newWidth, height: newHeight), true, 0.0)
            guard let context = UIGraphicsGetCurrentContext() else {
                UIGraphicsEndImageContext()
                return nil
            }
            context.setFillColor(UIColor.white.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: newWidth, height: newHeight))
            image.draw(at: CGPoint(x: marginLeftAndRight, y: 0))
            if originalWidth > newWidth {
                let rightMargin = 1440 - newWidth // Assuming the target width is 1440 pixels
                context.setFillColor(UIColor.white.cgColor)
                context.fill(CGRect(x: newWidth, y: 0, width: rightMargin, height: newHeight))
            }
            newImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
        }

        return newImage
    }
    func initializeGlobalArrays(width: Int, height: Int) {
        self.huiDuColour.removeAll()
        self.whiteColour.removeAll()
        huiDuColour = Array(repeating: Array(repeating: 0, count: height + 19), count: width + 2)
        whiteColour = Array(repeating: Array(repeating: 0, count: height + 19), count: width + 2)
    }
    public func bitmapToRGBbyteWIFI1(_ bitmapOrg: UIImage, constractValue: Int) -> [UInt8]? {
        var grayArrayList = [UInt8]()
        let height = bitmapOrg.size.height
        let width = bitmapOrg.size.width
        initializeGlobalArrays(width: Int(width), height: Int(height))
        print("BitmapWidth: \(width)")
        print("BitmapHeight: \(height)")
        var getBufferSize = Int(height)
        var pixels = [UInt8](repeating: 0, count: Int(width * height * 4))
        guard let cgImage = bitmapOrg.cgImage else {
            return nil
        }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let context = CGContext(data: &pixels, width: Int(width), height: Int(height), bitsPerComponent: 8, bytesPerRow: Int(width * 4), space: colorSpace, bitmapInfo: bitmapInfo.rawValue)
        context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        var k = 0
        var sendI = 0
        var mathFlag = 0
        var m = 0
        var n = 0
        for i in 0..<Int(height) {
            k = 0
            sendI = 0
            m += 1
            n = 0
            for j in 0..<Int(width) {
                let offset = 4 * (Int(width) * i + j)
                let red = pixels[offset]
                let green = pixels[offset + 1]
                let blue = pixels[offset + 2]
                let grey = Int(Double(red) * 0.3 + Double(green) * 0.59 + Double(blue) * 0.11)
                
                 if grey < constractValue {
                    
                     mathFlag = 1
                     huiDuColour[n][m] = 1
                     whiteColour[n][m] = 0
                    
                 }
                 if grey > constractValue {
                     mathFlag = 0
                     huiDuColour[n][m] = 0
                     whiteColour[n][m] = 0
                     
                 }
                k += 1
                n += 1
            }
        }
        
        return grayArrayList
    }
    //
    
}


//
extension UIImage {
    func resized(to size: CGSize) -> UIImage? {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int = UInt64()
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(red: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: CGFloat(a) / 255)
    }
}

