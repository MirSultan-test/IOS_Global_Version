//
//  PrintingPageController.swift
//  Runner
//
//  Created by sang on 20/11/23.
//
//import SPIndicator
import CoreBluetooth
import UIKit
import SPIndicator
//loading
import SVProgressHUD
import Foundation
extension UIColor {
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}


class PrintingPageController: UIViewController , UITextFieldDelegate, UIPickerViewDataSource, UIPickerViewDelegate, CBCentralManagerDelegate, CBPeripheralDelegate,UIScrollViewDelegate {
    let scrollView: UIScrollView = {
            let scrollView = UIScrollView()
            scrollView.translatesAutoresizingMaskIntoConstraints = false
            return scrollView
        }()

    
    
    var listofconstract = ["1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20",
                               "21","22","23","24","25","26","27","28","29","30","31","32","33","34","35","36","37","38","39","40",
                               "41","42","43","44","45","46","47","48","49","50","51","52","53","54","55","56","57","58","59","60",
                               "61","62","63","64","65","66","67","68","69","70","71","72","73","74","75","76","77","78","79","80",
                               "81","82","83","84","85","86","87","88","89","90","91","92","93","94","95","96","97","98","99","100",
                               "101","102","103","104","105","106","107","108","109","110","111","112","113","114","115","116","117","118","119","120",
                               "121","122","123","124","125","126","127","128","129","130","131","132","133","134","135","136","137","138","139","140",
                               "141","142","143","144","145","146","147","148","149","150","151","152","153","154","155","156","157","158","159","160",
                               "161","162","163","164","165","166","167","168","169","170","171","172","173","174","175","176","177","178","179","180",
                               "181","182","183","184","185","186","187","188","189","190","191","192","193","194","195","196","197","198","199","200",
                               "201","202","203","204","205","206","207","208","209","210","211","212","213","214","215","216","217","218","219","220",
                               "221","222","223","224","225","226","227","228","229","230","231","232","233","234","235","236","237","238","239","240",
                               "241","242","243","244","245","246","247","248","249","250","251","252","253","254"
                               
        ]
//bluetooth
    var isMyPeripheralConected = false
    var centralManager: CBCentralManager!
        var discoveredPeripherals: [CBPeripheral] = []
    var discoveredPeripheralIdentifiers: Set<UUID> = []
    var peripheral:CBPeripheral!
    //data get
    var imageData: Data?
    var imageWidth: Int?
    var imageHeight: Int?
    var printterType: String?
    var printercategory: String?
    var howmanycopies: Int?
    var howmuchprintspeed: Int?
    var howmuchdensity: Int?
    var constract_value_get: Double?
    var languageCode:String?
    var progressBar: UIProgressView!
    
    let checkboxView = UIView()
    let differLabel = UILabel()
    let checkboxImageView = UIImageView()
    var isChecked = false
    //secondview
    let plusLabel = UILabel()
    let plusImageView = UIImageView()
    var isChecked_plus = false

    override func viewDidLoad() {
        super.viewDidLoad()
        
        print("Print Category \(printercategory)");
        print(imageWidth)
        
        selectedOption = selectContrastLabel.text

        // Do any additional setup after loading the view.
        setupScrollView()
        setupToolbar()
        addImageView()
        if ( imageWidth! >= 800)
        {
            checkDiffer()
            
        }
        else{
            checkDiffer2()
            isChecked_plus = false;
        }
        
        addStatusView()
        addAdditionalView()
        addDensityView()
        addPrintSpeedView()
        addContrastView()
        addPrintButton()
        //setup pickerview
       
        //get previous saved data
        savedpreviousData()
        //bluetooth
       
        
        
        centralManager = CBCentralManager(delegate: self, queue: nil)
        centralManager = CBCentralManager(delegate: self, queue: nil)
        if isMyPeripheralConected == true {
            disconnectFromPeripheral()
        }
        getDaatafromFlutter()
        restartScanning()
        
        //checking
        let gestureRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
               scrollView.addGestureRecognizer(gestureRecognizer)
        //2025-09-04 by angenl
        selectedOption = selectContrastLabel.text
        //timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateProgress), userInfo: nil, repeats: true)
    }
    //hello
    let newProgressValue: Float = 0.0
    var progressValue: Float = 0.0
    @objc func updateProgress() {
            // Update progress value
            progressValue = progressValue +  0.1 // You can adjust this increment as needed

            // Update the progress dialog
            SVProgressHUD.showProgress(progressValue, status: "Updating...")

            // Check if progress reaches 1.0, and dismiss the progress dialog
            if progressValue >= 1.0 {
                SVProgressHUD.dismiss()
                timer?.invalidate() // Stop the timer
            }
        }
    deinit {
           timer?.invalidate()
       }
    //hello
    
    @objc func handleLongPress(_ gestureRecognizer: UILongPressGestureRecognizer) {
           if gestureRecognizer.state == .began {
               // Handle the long press as needed
               print("Long press detected")
           }
       }
    func setupScrollView() {
        view.addSubview(scrollView)

        // Set up scrollView layout constraints
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        // Set up scrollView properties
        scrollView.delegate = self
        scrollView.isScrollEnabled = true
        scrollView.showsVerticalScrollIndicator = true
        scrollView.showsHorizontalScrollIndicator = false

        // Set up scrollView content size
        scrollView.contentSize = view.bounds.size
    }
    func startScanning() {
        centralManager.scanForPeripherals(withServices: nil, options: nil)
    }

    func stopScanning() {
        centralManager.stopScan()
    }
    func restartScanning() {
        // Clear the previous list of discovered peripherals
        discoveredPeripheralIdentifiers.removeAll()
        discoveredPeripherals.removeAll()

        // Start scanning again
        startScanning()
    }
    //get data from cross platform
    func getDaatafromFlutter()
    {
      /*
       if let imageData = imageData {
           imageView.image = UIImage(data: imageData)
               }
       */
        /*
         if let imageData = imageData {
             if let originalImage = UIImage(data: imageData) {
                 // Resize the image to a specific width and height
                 let resizedImage = resizeImage(originalImage, targetSize: CGSize(width: 120, height: 120))
                 
                 // Set the resized image to the imageView
                 imageView.image = resizedImage
             }
         }
         */
        
        
        if let imageData = imageData {
            if let originalImage = UIImage(data: imageData) {
                
                imageView.image = originalImage
                imageView.contentMode = .scaleAspectFit
                imageView.clipsToBounds = true
            }
        }

    }
    func resizeImage(_ image: UIImage, targetSize: CGSize) -> UIImage {
        let size = image.size

        let widthRatio  = targetSize.width  / size.width
        let heightRatio = targetSize.height / size.height

        var newSize: CGSize
        if widthRatio > heightRatio {
            newSize = CGSize(width: size.width * heightRatio, height: size.height * heightRatio)
        } else {
            newSize = CGSize(width: size.width * widthRatio, height: size.height * widthRatio)
        }

        let rect = CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height)

        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: rect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return newImage ?? UIImage() // Return a default image if resizing fails
    }
    
    //bluetooth
   
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            // Start scanning for Bluetooth devices
            centralManager.scanForPeripherals(withServices: nil, options: nil)
        } else {
            // Handle other states (e.g., .poweredOff, .unsupported, .unauthorized, .resetting, .unknown)
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi: NSNumber) {
        // Add the discovered peripheral to the array
    /*
     if !discoveredPeripherals.contains(peripheral) {
         if let peripheralName = peripheral.name, !peripheralName.isEmpty {
             discoveredPeripherals.append(peripheral)
             
         }
        
       
         
     }
     */
        guard !discoveredPeripheralIdentifiers.contains(peripheral.identifier) else {
            print("Peripheral already in the list: \(peripheral)")
            return
        }

        // Add the discovered peripheral to the set and array
        discoveredPeripheralIdentifiers.insert(peripheral.identifier)
        discoveredPeripherals.append(peripheral)

        print("Peripheral added to the list: \(peripheral)")
           
          
            
        
        //discoveredPeripheralIdentifiers.insert(peripheral.identifier)
       // discoveredPeripherals.append(peripheral)
              // Reload the table view on the main thread
              
    }
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        if let error = error {
            print("Failed to connect to peripheral: \(error.localizedDescription)")
            SPIndicator.present(title: "\(languageFile.getFailed(forLanguage: languageCode!))", message: "\(error.localizedDescription)", preset: .error, from: .bottom)
        } else {
            print("Failed to connect to peripheral")
        SPIndicator.present(title: "\(languageFile.getFailed(forLanguage: languageCode!))", message: "\(languageFile.getFailed_message(forLanguage: languageCode!))", preset: .error, from: .bottom)
        }
        // Perform any necessary error handling or recovery steps
        
    }
   
    
    let BEAN_NAME = "AC695X_1X(BLE)"
   @objc  func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
       end()
       startLoading()
       
       
             isMyPeripheralConected = true
             peripheral.delegate = self
             peripheral.discoverServices(nil)
         
     
       print("Connected  \(peripheral.name)")
         var statusMessage = "Connected Successfully with this device : "+BEAN_NAME.description
       
       SPIndicator.present(title: "\(languageFile.getConnetced(forLanguage: languageCode!))", message: "\(languageFile.getConnetced(forLanguage: languageCode!))", preset: .done, from: .bottom)
       //self.dismiss(animated: true, completion: nil)
         
   }
  

    func centralManager(_ central: CBCentralManager, connectionEventDidOccur event: CBConnectionEvent, for peripheral: CBPeripheral) {
        print("not connect")
    }
     
     func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
                  guard let services = peripheral.services else { return }
                  
                  for service in services {
                    peripheral.discoverCharacteristics(nil, for: service)
                      print("Discoveri")
                      self.flag_true = 0
                  }
              }
    var fff:Int = 0
    var flag_true: Int = 0
    private var printerCharacteristic: CBCharacteristic!
    
  
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
       
        
        
                guard let characteristics = service.characteristics else { return }
        print("PrintArif")
        
        startLoading()
        
                
                for characteristic in characteristics {
                    let myString = printerLabel.text
                    
                    if myString!.contains("PL") {
                        if(characteristic.uuid == CBUUID(string: "49535343-8841-43F4-A8D4-ECBE34729BB3"))
                        {
                            
                                flag_true = flag_true + 1
                                printerCharacteristic = characteristic
                                let imageWidth: CGFloat = CGFloat(Int(imageWidth!))
                                let imageHeight: CGFloat = CGFloat(Int(imageHeight!))
                                var checking: Int? = 0
                               
                                for _ in 0..<1 {
                                                                    if let imageData = imageData, let originalImage = UIImage(data: imageData) {
                                                                        let newSize = CGSize(width: originalImage.size.width, height: originalImage.size.height)
                                                                        UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                                                                        UIColor.white.setFill()
                                                                        UIRectFill(CGRect(origin: .zero, size: newSize))
                                                                        originalImage.draw(in: CGRect(origin: .zero, size: newSize))
                                                                        if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                                                            UIGraphicsEndImageContext()
                                                                            
                                                                            
                                                                            print(characteristic)
                                                                           
                                                                               
                                                                            print("First Time")
                                                                            var copy_String = countTextField.text
                                                                            if ( isChecked == true)
                                                                            {
                                                                                //covertToGrayScalezAngenl244(with: convertGreyImgByFloyd(newImage) ?? newImage, cph: peripheral, charch: characteristic)
                                                                                convertToGrayScaleAndPrint(with: convertGreyImgByFloyd(newImage) ?? newImage, peripheral: peripheral, characteristic: characteristic)
                                                                               
                                                                            }
                                                                            else{
                                                                              
                                                                               // covertToGrayScalezAngenl244(with: newImage, cph: peripheral, charch: characteristic)
                                                                                convertToGrayScaleAndPrint(with: newImage, peripheral: peripheral, characteristic: characteristic)
                                                                            }
                                                                            //convertToGrayScaleAndPrint(with: newImage, peripheral: peripheral, characteristic: characteristic)
                                                                            
                                                                            
                                                                        }
                                                                        
                                                                    }
                                                                }
                                
                                
                                break
                                
                              
                            
                            //if close
                        }
                        
                     /*
                      if characteristic.properties.contains(.writeWithoutResponse) {
                          flag_true = flag_true + 1
                          printerCharacteristic = characteristic
                          let imageWidth: CGFloat = CGFloat(Int(imageWidth!))
                          let imageHeight: CGFloat = CGFloat(Int(imageHeight!))
                          var checking: Int? = 0
                         
                          for _ in 0..<1 {
                                                              if let imageData = imageData, let originalImage = UIImage(data: imageData) {
                                                                  let newSize = CGSize(width: originalImage.size.width, height: originalImage.size.height)
                                                                  UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                                                                  UIColor.white.setFill()
                                                                  UIRectFill(CGRect(origin: .zero, size: newSize))
                                                                  originalImage.draw(in: CGRect(origin: .zero, size: newSize))
                                                                  if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                                                      UIGraphicsEndImageContext()
                                                                      
                                                                      
                                                                      print(characteristic)
                                                                     
                                                                         
                                                                      print("First Time")
                                                                      var copy_String = countTextField.text
                                                                      convertToGrayScaleAndPrint(with: newImage, peripheral: peripheral, characteristic: characteristic)
                                                                      
                                                                      
                                                                  }
                                                                  
                                                              }
                                                          }
                          
                          
                          break
                          
                        
                      }
                      */
                        
                        
                        //if close
                        
                    }
                    else{
                        if characteristic.properties.contains(.writeWithoutResponse) {
                            printerCharacteristic = characteristic
                            let imageWidth: CGFloat = 320.0
                            let imageHeight: CGFloat = 240.0
                            var checking: Int? = 0
                            
                           
                            for _ in 0..<1 {
                                                                  if let imageData = imageData, let originalImage = UIImage(data: imageData) {
                                                                      let newSize = CGSize(width: originalImage.size.width, height: originalImage.size.height)
                                                                      UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                                                                      UIColor.white.setFill()
                                                                      UIRectFill(CGRect(origin: .zero, size: newSize))
                                                                      originalImage.draw(in: CGRect(origin: .zero, size: newSize))
                                                                      if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                                                          UIGraphicsEndImageContext()
                                                                          
                                                                          
                                                                          print(characteristic)
                                                                         
                                                                             
                                                                        
                                                                          if ( isChecked == true)
                                                                          {
                                                                              print("First Time")
                                                                              guard let jjjjj = convertGreyImgByFloyd(newImage)
                                                                              else {
                                                                                  print("KKKKKKKKK")
                                                                                  return
                                                                              }
                                                                              covertToGrayScalezAngenl244(with: convertGreyImgByFloyd(newImage) ?? newImage, cph: peripheral, charch: characteristic)
                                                                             
                                                                          }
                                                                          else{
                                                                              print("SSSS Time")
                                                                              covertToGrayScalezAngenl244(with: newImage, cph: peripheral, charch: characteristic)
                                                                          }
                                                                         // covertToGrayScalezAngenl244(with: newImage, cph: peripheral, charch: characteristic)
                                                                        //  covertToGrayScalezAngenl2(with: newImage, cph: peripheral, charch: characteristic)
                                                                          
                                                                      }
                                                                      
                                                                  }
                                                              }
                           
                            break
                            
                          
                        }
                    }
                }
        
       func convertGreyImgByFloyd(img: UIImage) -> UIImage? {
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
        func convertGreyImgByFloyd(_ img: UIImage) -> UIImage? {
             // Assuming PrintContrast is a global variable or defined elsewhere

         /*
          guard let cgImage = img.cgImage else {
              return nil
          }

          let width = cgImage.width
          let height = cgImage.height

          var pixels = [UInt32](repeating: 0, count: width * height)
          var gray = [Int](repeating: 0, count: width * height)

          let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)

          context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

          for i in 0..<height {
              for j in 0..<width {
                  let index = width * i + j
                  let grey = pixels[index]
                  let red = Int((grey & 0x00FF0000) >> 16)
                  gray[index] = red
              }
          }

          var e = 0

          for i in 0..<height {
              for j in 0..<width {
                  let g = gray[width * i + j]

                  
                      if g >= 128 {
                          pixels[width * i + j] = 0xffffffff
                          e = g - 255
                      } else {
                          pixels[width * i + j] = 0xff000000
                          e = g
                      }
                  

                  if j < width - 1 && i < height - 1 {
                      // Right pixel
                      gray[width * i + j + 1] += 3 * e / 8
                      // Bottom pixel
                      gray[width * (i + 1) + j] += 3 * e / 8
                      // Bottom right pixel
                      gray[width * (i + 1) + j + 1] += e / 4
                  } else if j == width - 1 && i < height - 1 {
                      // Bottom pixel
                      gray[width * (i + 1) + j] += 3 * e / 8
                  } else if j < width - 1 && i == height - 1 {
                      // Right pixel
                      gray[width * i + j + 1] += e / 4
                  }
              }
          }

          let uiImage = UIImage(cgImage: context!.makeImage()!)

          return uiImage
          */
            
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
        //for cpcl
        func compressImage(_ image: UIImage) -> UIImage {
            // Set the desired compression quality (adjust as needed)
            let compressionQuality: CGFloat = 0.5
            if let imageData = image.jpegData(compressionQuality: compressionQuality) {
                if let compressedImage = UIImage(data: imageData) {
                    return compressedImage
                    print("Convert")
                }
            }
            // In case of any error, return the original image itself
            return image
        }
  /*
   func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
       
      
               guard let characteristics = service.characteristics else { return }
               
               for characteristic in characteristics {
                   if printercategory == "cpcl"
                   {
                       if flag_true == 0 {
                           if characteristic.properties.contains(.writeWithoutResponse) {
                               printerCharacteristic = characteristic
                               flag_true = flag_true + 1
                               for _ in 0..<1 {
                                   if let imageData = imageData, let originalImage = UIImage(data: imageData) {
                                       let newSize = CGSize(width: originalImage.size.width, height: originalImage.size.height)
                                       UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                                       UIColor.white.setFill()
                                       UIRectFill(CGRect(origin: .zero, size: newSize))
                                       originalImage.draw(in: CGRect(origin: .zero, size: newSize))
                                       if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                           UIGraphicsEndImageContext()
                                           
                                           
                                           print(characteristic)
                                          
                                              
                                           print("First Time")
                                           var copy_String = countTextField.text
                                           if let  mmm  = Int(copy_String!){
                                               convertToGrayScaleAndPrint(with: newImage, peripheral: peripheral, characteristic: characteristic)
                                           }
                                           
                                           
                                       }
                                       
                                   }
                               }
                               
                           }
                           
                       }
                       
                   }
                   //if  close
                   else {
                       print("ELSE ")
                       if flag_true == 0 {
                           for characteristic in characteristics {
                               if characteristic.properties.contains(.writeWithoutResponse) {
                                   printerCharacteristic = characteristic
                                   flag_true = flag_true + 1
                                   for _ in 0..<1 {
                                       if let imageData = imageData, let originalImage = UIImage(data: imageData) {
                                           let newSize = CGSize(width: originalImage.size.width, height: originalImage.size.height)
                                           UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                                           UIColor.white.setFill()
                                           UIRectFill(CGRect(origin: .zero, size: newSize))
                                           originalImage.draw(in: CGRect(origin: .zero, size: newSize))
                                           if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                               UIGraphicsEndImageContext()
                                               
                                               
                                               print(characteristic)
                                              
                                                  
                                               print("First Time")
                                               covertToGrayScalezAngenl244(with: newImage, cph: peripheral, charch: characteristic)
                                             //  covertToGrayScalezAngenl2(with: newImage, cph: peripheral, charch: characteristic)
                                               
                                           }
                                           
                                       }
                                   }
                                   
                               }
                           }
                           //for
                          
                           
                       }
                   }
                   
                   if characteristic.properties.contains(.writeWithoutResponse) {
                       printerCharacteristic = characteristic
                       
                       for _ in 0..<1 {
                           if let imageData = imageData, let originalImage = UIImage(data: imageData) {
                               let newSize = CGSize(width: originalImage.size.width, height: originalImage.size.height)
                               UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                               UIColor.white.setFill()
                               UIRectFill(CGRect(origin: .zero, size: newSize))
                               originalImage.draw(in: CGRect(origin: .zero, size: newSize))
                               if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                   UIGraphicsEndImageContext()
                                  
                                  // print("Shared")
                                 //  print(characteristic)
                                   if printercategory == "esc"
                                   {
                                     // print("Yes")
                                      // covertToGrayScalezAngenl2(with: newImage, cph: peripheral, charch: characteristic)
                                   }
                                   else if printercategory == "cpcl"
                                   {
                                      // print("NoAAAAA")
                                       if fff == 0 {
                                           print("First Time")
                                         //  convertToGrayScaleAndPrint(with: newImage, peripheral: peripheral, characteristic: characteristic)
                                           fff = fff + 1
                                       }
                                       else {
                                           print("SecondTime")
                                       }
                                   
                                       
                                       break
                                   }
                                  
                                   

                               }
                           }
                           }
                       //image set
                       break
                       
                     
                   }
               }
       //for cpcl
       func compressImage(_ image: UIImage) -> UIImage {
           // Set the desired compression quality (adjust as needed)
           let compressionQuality: CGFloat = 0.5
           if let imageData = image.jpegData(compressionQuality: compressionQuality) {
               if let compressedImage = UIImage(data: imageData) {
                   return compressedImage
                   print("Convert")
               }
           }
           // In case of any error, return the original image itself
           return image
       }
   */
        
        
        //convert
       
        //convert
        
        func convertToGrayScaleAndPrint(with image: UIImage, peripheral: CBPeripheral, characteristic: CBCharacteristic) {
            startLoading()
            
            if let imageData_convert = imageData {
                if let converted_image = UIImage(data: imageData_convert) {
                    let newImage = convertImageToDifferentColorScale(with: converted_image, imageStyle: "CIPhotoEffectNoir")
                    let compressionQuality: CGFloat = 0.5
                      let compressedImage = compressImage(newImage)
                   //print("Ariful ")
                  //  print(converted_image)
                 //   print(compressedImage)
                   
                    
                   
                    guard let cpclData = covertToGrayScalezAngen_cpcl(with: compressedImage) else {
                        //print("Error: Unable to convert image to CPCL data.")
                        
                        return
                    }
                   print("CPCL \(cpclData)")
                    print(isChecked_plus)
                    if (isChecked_plus == true)
                    {
                        var copy_String22 = countTextField.text
                        var checkdatacount = 0
                        
                      
                        if var  mmm22  = Int(copy_String22!){
                            print("hhhhh")
                            for _ in 0..<mmm22
                            {
                                Thread.sleep(forTimeInterval: 2.0)
                                
                                //for
                                //if section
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
                                    
                                  var angenl_Count = 0
                                    var copy_String = countTextField.text
                                    var totaldatasend: Int = cpclData.count
                                    if var  mmm  = Int(copy_String!){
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
                                              Thread.sleep(forTimeInterval: 0.040)
                                             
                                                  
                                          }
                                         
                                            compressedPrintDataArrary.removeAll()
                                        }
                                        checkdatacount = checkdatacount + 1;
                                    
                                        
                                    }
                           
                                    
                                   
                                    
                                }
                                //for
                                
                                
                            }
                            
                            //
                            checkdatacount = checkdatacount + 1;
                        if var  mmm11  = Int(copy_String22!)
                        {
                            if (mmm11 == checkdatacount)
                            {
                                print("fffff")
                                self.end()
                                print("\(mmm11)")
                                print(checkdatacount )
                            
                                checkdatacount = 0
                                
                            }
                            else{
                                //self.end()
                                print("\(mmm11)")
                                print(checkdatacount )
                                print("KKKKK")
                                
                            }
                        }
                            //
                        }
                        
                       
                        //if section
                        
                    }
                    else{
                        //on else
                        var chunkSize = 179 // Specify the chunk size (adjust as needed)
                        var offset = 0
                  

                        // Create a concurrent dispatch queue for parallel execution
                        var angenl_Count = 0
                        var totaldata = 0;
                        var checkdatacount = 0
                        let dispatchQueue = DispatchQueue(label: "com.tht.CPCLProject", qos: .background, attributes: .concurrent)
                        //SPIndicator.present(title: "Printing", message: "Start Printing.", preset: .done, from: .bottom)
                        //SVProgressHUD.showProgress(0.5, status: "Loading...")
                       // SVProgressHUD.setDefaultAnimationType(SVProgressHUDAnimationType.flat)
                        var copy_String = countTextField.text
                        var totaldatasend: Int = cpclData.count
                        if var  mmm  = Int(copy_String!){
                            for _ in 0..<mmm
                            {
                                Thread.sleep(forTimeInterval: 2.0)
                                offset = 0
                                chunkSize = 179
                               // print("Ariful33 \(mmm)")
                                while offset < cpclData.count {
                                    let chunkLength = min(cpclData.count - offset, chunkSize)
                                    let chunkData = cpclData.subdata(in: offset..<offset + chunkLength)

                                    // Use GCD to send the data in parallel
                                    
                                        peripheral.writeValue(chunkData, for: characteristic, type: .withoutResponse)
                                    

                                    offset += chunkLength
                                    totaldata += chunkLength
                                    print("Total data \(totaldata)")
                                     print("Chank data : \(chunkData)")
                                    //count percentage
                                    var firstpercentage: Float  = Float((totaldata * 100) / totaldatasend)
                                    var secondPercentage: Float = (firstpercentage) / 100.0
                                    
                                    //SVProgressHUD.showProgress(secondPercentage, status: "Loading...")
                                    print("First \(firstpercentage)")
                                    print("Second \(secondPercentage)")
                                   
                                               // Introduce a delay between updates
                                            
                                   
                                   // Thread.sleep(forTimeInterval: 0.050) // Reduced delay to 0.005 seconds (5 milliseconds)
                                    angenl_Count = angenl_Count + 1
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
                            }
                           
                        }
                        
                      
                        
                 
                     
                            
                            checkdatacount = checkdatacount + 1;
                        if var  mmm11  = Int(copy_String!)
                        {
                            if (mmm11 == checkdatacount)
                            {
                                print("fffff")
                                self.end()
                                print("\(mmm11)")
                                print(checkdatacount )
                            
                                checkdatacount = 0
                                
                            }
                            else{
                                //self.end()
                                print("\(mmm11)")
                                print(checkdatacount )
                                print("KKKKK")
                                
                            }
                        }
                      
                        //on else
                        
                    }
                    
                 
                    
                    
                    
                  


                } else {
                    
                }
            }
        

        }
        
        var context = CIContext(options: nil)
                        func convertImageToDifferentColorScale(with originalImage:UIImage, imageStyle:String) -> UIImage {
                            let currentFilter = CIFilter(name: imageStyle)
                            currentFilter!.setValue(CIImage(image: originalImage), forKey: kCIInputImageKey)
                            let output = currentFilter!.outputImage
                            let context = CIContext(options: nil)
                            let cgimg = context.createCGImage(output!,from: output!.extent)
                            let processedImage = UIImage(cgImage: cgimg!)
                            return processedImage
                        }
                  
        func covertToGrayScalezAngen_cpcl(with image: UIImage) -> Data? {
         //   print("image width : \(image.size.width)")
           // print("image Height : \(image.size.height)")
            //SPIndicator.present(title: "Printing", message: "Start Printing.", preset: .done, from: .bottom)
            startLoading()
           
            
            let width = imageWidth!//Int(image.size.width)
            let height = imageHeight!//Int(image.size.height)
              //  print("good"+width.description+""+height.description)
                   // Pixels will be drawn in this array
                   var pixels = [UInt32](repeating: 0, count: width * height)
                   
                   let colorSpace = CGColorSpaceCreateDeviceRGB()
            
                   
                   // Create a context with pixels
                   guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else {
                       return nil
                   }
            context.setFillColor(UIColor.white.cgColor)
            context.fill(CGRect(origin: .zero, size: CGSize(width: width, height: height)))
            // Calculate the centered origin for drawing the image
                let originX = (width - Int(image.size.width)) / 2
                let originY = (height - Int(image.size.height)) / 2
                
                   
            context.draw(image.cgImage!, in: CGRect(x: originX, y: originY, width: Int(image.size.width), height: Int(image.size.height)))
                   
       
              
                 
                   var tt = 1
                     var bw = 0
                     var bytes = [UInt8](repeating: 0, count: width / 8 * height)
                    var p = [Int](repeating: 0, count: 8)
                     
           //solution for big text
            
           
             for y in 0..<height {
                 for x in 0..<(width / 8) {
                     for z in 0..<8 {
                         let rgbaPixel = pixels[y * width + x * 8 + z]
                         
                         let red = (rgbaPixel >> 16) & 0xFF
                         let green = (rgbaPixel >> 8) & 0xFF
                         let blue = rgbaPixel & 0xFF
                         //let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue) // Grayscale conversion formula
                       //  let gray = 0.2126 * Double(red) + 0.7152 * Double(green) + 0.0722 * Double(blue)
                         let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue)
                         let adjustedGray = 2.0 * (gray - 0.5) + 0.5


                         // Invert the condition to fix the black and white inversion
                         if var color_detec = Double(selectedOption!)
                         {
                             //color_detec =  128.0
                            // print("Select constract : \(color_detec)\(gray)\(adjustedGray)")
                             if gray > color_detec {
                                 p[z] = 0
                              //   print("get128")
                             } else {
                                 p[z] = 1
                               //  print("getless")
                             }
                         }
                         else{
                            // print("Failed")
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
            print("line 2 \(t_line2)")
            print("Line \(t_line3)")
            print("Line4 \(t_line4)")

            let cpclCommands = t_line1 + t_line2 + t_line3 + t_line4 + t_line5 + t_line6

            let imageData = Data(bytes: &bytes, count: bytes.count)
            print(imageData)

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

            return cpclData
            
               }
        //for esc
        func covertToGrayScalezAngenl2(with image: UIImage,  cph : CBPeripheral, charch : CBCharacteristic) -> Data? {
           // print("image width : \(image.size.width)")
           // print("image Height : \(image.size.height)")
            //SPIndicator.present(title: "Printing", message: "Start Printing.", preset: .done, from: .bottom)
           
            
            let width = imageWidth!//Int(image.size.width)
            let height = imageHeight!//Int(image.size.height)
              //  print("good"+width.description+""+height.description)
                   // Pixels will be drawn in this array
                   var pixels = [UInt32](repeating: 0, count: width * height)
                   
                   let colorSpace = CGColorSpaceCreateDeviceRGB()
            
                   
                   // Create a context with pixels
                   guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else {
                       return nil
                   }
            context.setFillColor(UIColor.white.cgColor)
            context.fill(CGRect(origin: .zero, size: CGSize(width: width, height: height)))
            // Calculate the centered origin for drawing the image
                let originX = (width - Int(image.size.width)) / 2
                let originY = (height - Int(image.size.height)) / 2
                
                   
            context.draw(image.cgImage!, in: CGRect(x: originX, y: originY, width: Int(image.size.width), height: Int(image.size.height)))
                   
       
              
                 
                   var tt = 1
                     var bw = 0
                     var bytes = [UInt8](repeating: 0, count: width / 8 * height)
                    var p = [Int](repeating: 0, count: 8)
                     
           //solution for big text
            
           
             for y in 0..<height {
                 for x in 0..<(width / 8) {
                     for z in 0..<8 {
                         let rgbaPixel = pixels[y * width + x * 8 + z]
                         
                         let red = (rgbaPixel >> 16) & 0xFF
                         let green = (rgbaPixel >> 8) & 0xFF
                         let blue = rgbaPixel & 0xFF
                         //let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue) // Grayscale conversion formula
                       //  let gray = 0.2126 * Double(red) + 0.7152 * Double(green) + 0.0722 * Double(blue)
                         let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue)
                         let adjustedGray = 2.0 * (gray - 0.5) + 0.5


                         // Invert the condition to fix the black and white inversion
                         if var color_detec = Double(selectedOption!)
                         {
                             //color_detec =  128.0
                            // print("Select constract : \(color_detec)\(gray)\(adjustedGray)")
                             if gray > 128 {
                                 p[z] = 0
                                // print("get128")
                             } else {
                                 p[z] = 1
                                // print("getless")
                             }
                         }
                         else{
                            // print("Failed")
                         }
                         
                     }
                     
                     let value = p[0] * 128 + p[1] * 64 + p[2] * 32 + p[3] * 16 + p[4] * 8 + p[5] * 4 + p[6] * 2 + p[7]
                     bytes[bw] = UInt8(value)
                     bw += 1
                 }
             }
            
            //right
            //test for small image
    
           
            // Assuming 'pixels', 'width', 'height', 'selectedOption', and 'bytes' are defined elsewhere in your code
          /*
           var p = [Int](repeating: 0, count: 8) // Initialize array to store binary values

           for y in 0..<height {
               for x in 0..<(width / 8) {
                   var value = 0
                   for z in 0..<8 {
                       let rgbaPixel = pixels[y * width + x * 8 + z]
                       
                       let red = (rgbaPixel >> 16) & 0xFF
                       let green = (rgbaPixel >> 8) & 0xFF
                       let blue = rgbaPixel & 0xFF
                       
                       // Grayscale conversion formulas
                       // Uncomment the formula you want to use or experiment with custom ones
                       // let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue) // Formula 1
                       // let gray = 0.2126 * Double(red) + 0.7152 * Double(green) + 0.0722 * Double(blue) // Formula 2
                       let gray = 0.3 * Double(red) + 0.59 * Double(green) + 0.11 * Double(blue) // Formula 3
                       
                       // Dithering (adjust the dithering pattern as needed)
                       let dither = [0, 32, 8, 40, 2, 34, 10, 42]
                       let threshold = 128 + dither[z % 8]
                       
                       // Check if 'selectedOption' is a valid Double
                       if let color_detec = Double(selectedOption!) {
                           print("checkData \(color_detec)")
                           
                           // Check if 'color_detec' is 182 or gray is less than the threshold
                           if color_detec == 128 || gray < Double(threshold) {
                               // Invert the condition to fix the black and white inversion
                               value += (gray > Double(threshold)) ? 0 : (1 << (7 - z))
                           }
                       } else {
                           print("Failed to convert 'selectedOption' to Double")
                       }
                   }
                   
                   // Calculate the value based on binary array 'p'
                 //  let value = p[0] * 128 + p[1] * 64 + p[2] * 32 + p[3] * 16 + p[4] * 8 + p[5] * 4 + p[6] * 2 + p[7]
                   bytes[bw] = UInt8(value)
                           bw += 1
               }
           }

           */
            
            //text
         
           

                var commandData = Data()
            
            commandData.append(0x1D)
            commandData.append(0x0E)
            commandData.append(0x1C)
            commandData.append(0x60)
            //commandData.append(0x80)
                 
            commandData.append(0x4D)
               
            commandData.append(0x53)
            //speed
            let speed_string = speedTextField.text
            if let printSpeedNow = Int(speed_string!)
            {
                switch printSpeedNow {
                case 6:
                    let new_valesS = UInt8(6)
                    commandData.append(new_valesS)
                case 5:
                    let new_valesS = UInt8(5)
                    commandData.append(new_valesS)
                case 4:
                    let new_valesS = UInt8(4)
                    commandData.append(new_valesS)
                case 3:
                    let new_valesS = UInt8(3)
                    commandData.append(new_valesS)
                case 2:
                    let new_valesS = UInt8(2)
                    commandData.append(new_valesS)
                case 1:
                    let new_valesS = UInt8(1)
                    commandData.append(new_valesS)
                default:
                    let new_valesS = UInt8(3)
                    commandData.append(new_valesS)
                }
            }
            else{
               // print("Can not convert")
            }
            
            
            //speed
            
            
            commandData.append(0x1C)   //command use cpcl
            commandData.append(0x60)
            commandData.append(0x7E)
            commandData.append(0x7E)
            let density_string = valueLabel.text
            if let density_Value_int = Int(density_string!)
            {
                let new_valesSN = UInt8(density_Value_int)
                commandData.append(new_valesSN)
                
            }
            else{
                //print("Can not convert")
            }
           
            commandData.append(0x1D)
          
            
            var  StartInt: Int = 0;
            let  PrintDensityNow: Int = 12;
            StartInt = PrintDensityNow+0;
            let  density_value = UInt8(PrintDensityNow)
           // print("density\(density_value)")
            //commandData.append(density_value)
            
            
            commandData.append(0x76)
            commandData.append(0x30)
            commandData.append(0x00)
            let widthX  = imageWidth!
            let heightX = imageHeight!
                    let widthL=widthX/8%256
                    let widthH=widthX/8/256
                    let heightL=heightX%256
                    let heightH=heightX/256
                    let valrues: [UInt8] = [1, 2, 3, 4]
                   let new_vales1 = UInt8(widthL)
            commandData.append(new_vales1)
                    let new_vales2 = UInt8(widthH)
            commandData.append(new_vales2)
                   let  new_vales3 = UInt8(heightL)
            commandData.append(new_vales3)
                   let  new_vales4 = UInt8(heightH)
            commandData.append(new_vales4)

                   commandData.append(contentsOf: bytes)
            commandData.append(0x1C)
            commandData.append(0x5E)
            print(commandData)
            let queue = DispatchQueue(label: "com.example.printingQueue", attributes: .concurrent)
            let group = DispatchGroup()
            var  print_count: Int  = 0
            let  copystring = countTextField.text
            howmanycopies = Int(copystring!)
            for _ in 0..<howmanycopies! {
               
                cph.writeValue(commandData, for: charch, type: .withResponse)
               
               
              //  print("jjjjllll")
            }
        
        //    print("hhhhhhhh")
    
                return commandData;
            
            
            
               }
        
        //
        func covertToGrayScalezAngenl244(with image: UIImage,  cph : CBPeripheral, charch : CBCharacteristic) -> Data? {
            //print("image width : \(image.size.width)")
           // print("image Height : \(image.size.height)")
            //SPIndicator.present(title: "Printing", message: "Start Printing.", preset: .done, from: .bottom)
            startLoading()
           
            
            let width = imageWidth!//Int(image.size.width)
            let height = imageHeight!//Int(image.size.height)
               // print("good"+width.description+""+height.description)
                   // Pixels will be drawn in this array
                   var pixels = [UInt32](repeating: 0, count: width * height)
                   
                   let colorSpace = CGColorSpaceCreateDeviceRGB()
            
                   
                   // Create a context with pixels
                   guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else {
                       return nil
                   }
            context.setFillColor(UIColor.white.cgColor)
            context.fill(CGRect(origin: .zero, size: CGSize(width: width, height: height)))
            // Calculate the centered origin for drawing the image
                let originX = (width - imageWidth!) / 2
                let originY = (height - imageHeight!) / 2
                
                   
            context.draw(image.cgImage!, in: CGRect(x: originX, y: originY, width: imageWidth!, height: imageHeight!))
                   
       
              
                 
                   var tt = 1
                     var bw = 0
                     var bytes = [UInt8](repeating: 0, count: width / 8 * height)
                    var p = [Int](repeating: 0, count: 8)
                     
           //solution for big text
            
           
             for y in 0..<height {
                 for x in 0..<(width / 8) {
                     for z in 0..<8 {
                         let rgbaPixel = pixels[y * width + x * 8 + z]
                         
                         let red = (rgbaPixel >> 16) & 0xFF
                         let green = (rgbaPixel >> 8) & 0xFF
                         let blue = rgbaPixel & 0xFF
                         //let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue) // Grayscale conversion formula
                       //  let gray = 0.2126 * Double(red) + 0.7152 * Double(green) + 0.0722 * Double(blue)
                         let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue)
                         let adjustedGray = 2.0 * (gray - 0.5) + 0.5


                         // Invert the condition to fix the black and white inversion
                         if var color_detec = Double(selectedOption!)
                         {
                             //color_detec =  128.0
                            
                             if gray > color_detec{
                                 p[z] = 0
                               
                             } else {
                                 p[z] = 1
                                
                             }
                         }
                         else{
                             //print("Failed")
                         }
                         
                     }
                     
                     let value = p[0] * 128 + p[1] * 64 + p[2] * 32 + p[3] * 16 + p[4] * 8 + p[5] * 4 + p[6] * 2 + p[7]
                     bytes[bw] = UInt8(value)
                     bw += 1
                 }
             }
            
            
         
           

                var commandData = Data()
            
            commandData.append(0x1D)
            commandData.append(0x0E)
            commandData.append(0x1C)
            commandData.append(0x60)
            //commandData.append(0x80)
                 
            commandData.append(0x4D)
               
            commandData.append(0x53)
            //speed
            let speed_string = speedTextField.text
            if let printSpeedNow = Int(speed_string!)
            {
                switch printSpeedNow {
                case 6:
                    let new_valesS = UInt8(6)
                    commandData.append(new_valesS)
                case 5:
                    let new_valesS = UInt8(5)
                    commandData.append(new_valesS)
                case 4:
                    let new_valesS = UInt8(4)
                    commandData.append(new_valesS)
                case 3:
                    let new_valesS = UInt8(3)
                    commandData.append(new_valesS)
                case 2:
                    let new_valesS = UInt8(2)
                    commandData.append(new_valesS)
                case 1:
                    let new_valesS = UInt8(1)
                    commandData.append(new_valesS)
                default:
                    let new_valesS = UInt8(3)
                    commandData.append(new_valesS)
                }
            }
            else{
               // print("Can not convert")
            }
            
            
            //speed
            
            
            commandData.append(0x1C)   //command use cpcl
            commandData.append(0x60)
            commandData.append(0x7E)
            commandData.append(0x7E)
            let density_string = valueLabel.text
            if let density_Value_int = Int(density_string!)
            {
                let new_valesSN = UInt8(density_Value_int)
                commandData.append(new_valesSN)
                
            }
            else{
                //print("Can not convert")
            }
           
            commandData.append(0x1D)
          
            
            var  StartInt: Int = 0;
            let  PrintDensityNow: Int = 12;
            StartInt = PrintDensityNow+0;
            let  density_value = UInt8(PrintDensityNow)
           // print("density\(density_value)")
            //commandData.append(density_value)
            
            
            commandData.append(0x76)
            commandData.append(0x30)
            commandData.append(0x00)
            let widthX  = imageWidth!
            let heightX = imageHeight!
                    let widthL=widthX/8%256
                    let widthH=widthX/8/256
                    let heightL=heightX%256
                    let heightH=heightX/256
                    let valrues: [UInt8] = [1, 2, 3, 4]
                   let new_vales1 = UInt8(widthL)
            commandData.append(new_vales1)
                    let new_vales2 = UInt8(widthH)
            commandData.append(new_vales2)
                   let  new_vales3 = UInt8(heightL)
            commandData.append(new_vales3)
                   let  new_vales4 = UInt8(heightH)
            commandData.append(new_vales4)

                   commandData.append(contentsOf: bytes)
            commandData.append(0x1C)
            commandData.append(0x5E)
            print(commandData)
            let queue = DispatchQueue(label: "com.example.printingQueue", attributes: .concurrent)
            let group = DispatchGroup()
            var  print_count: Int  = 0
            let  copystring = countTextField.text
            howmanycopies = Int(copystring!)
            for _ in 0..<howmanycopies! {
               
                cph.writeValue(commandData, for: charch, type: .withoutResponse)
               
                //Thread.sleep(forTimeInterval: 0.020)
            }
        
            self.end()
    
                return commandData;
            
            
            
               }

    }
    
    //view
   
    
    func savedpreviousData(){
       
        if let retrievedDensityValue = retrieveTextFromUserDefaults(key: "Density") {
            //print("Density: \(retrievedDensityValue)")
            valueLabel.text = retrievedDensityValue
           if  let density_previousInt = Float(retrievedDensityValue)
            {
               densitySlider.value = density_previousInt
            }
            
        }
        if let retrievedPrinterSpeedValue = retrieveTextFromUserDefaults(key: "printer_speed") {
          //  print("Printer Speed: \(retrievedPrinterSpeedValue)")
            speedTextField.text = retrievedPrinterSpeedValue
        }
        if let retrievedPrinterConstractValue = retrieveTextFromUserDefaults(key: "constract") {
            //print("Printer Speed: \(retrievedPrinterConstractValue)")
            selectContrastLabel.text = retrievedPrinterConstractValue
            
        }
        
        
        //ddd
        if ( imageWidth! >= 800)
        {
            
            if let retrivedplusvalue = retrieveTextFromUserDefaults(key: "plus") {
                //print("Printer Speed: \(retrievedPrinterConstractValue)")
                if (retrivedplusvalue == "1")
                {
                    isChecked_plus = true
                    plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
                }
                else{
                    isChecked_plus = false
                    plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
                    
                }
                
            }
        }
        else{
            
            isChecked_plus = false;
        }
        
        
        //deff
        if let retriveddeffvalue = retrieveTextFromUserDefaults(key: "deff") {
            //print("Printer Speed: \(retrievedPrinterConstractValue)")
            if (retriveddeffvalue == "1")
            {
                isChecked = true
                checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
            }
            else{
                isChecked = false
                checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
                
            }
            
        }
        
    }
    let languageFile = LanguageFile()
    func setupToolbar() {
        let toolbar = UIToolbar()
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toolbar)
        let toolbarTapGesture = UITapGestureRecognizer(target: self, action: #selector(toolbarTapped))
                toolbar.addGestureRecognizer(toolbarTapGesture)

        // Add left image
        let leftImage = UIImage(named: "image1")
        let leftButton = UIBarButtonItem(image: leftImage, style: .plain, target: self, action: #selector(leftButtonTapped))

        // Add flexible space to push the text label to the center
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)

        // Add label with "Print Preview" text
        let label = UILabel()
        label.text = languageFile.getPrint_preview(forLanguage: languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)

        // Add right image
        let rightImage = UIImage(named: "image")
        let rightButton = UIBarButtonItem(image: rightImage, style: .plain, target: self, action: #selector(rightButtonTapped))

        // Set up the toolbar with the left button, label, and right button
        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace, rightButton], animated: false)

        // Set toolbar height constraint
        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true

        // Set toolbar layout constraints
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            toolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
            toolbar.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    @objc func toolbarTapped() {
            // Handle toolbar tap
        //discoveredPeripherals.removeAll()
        disconnectFromPeripheral()
        self.dismiss(animated: true, completion: nil)
        }
    @objc func leftButtonTapped() {
        // Handle left button tap
        //discoveredPeripherals.removeAll()
        disconnectFromPeripheral()
        self.dismiss(animated: true, completion: nil)
    }

    @objc func rightButtonTapped() {
        // Handle right button tap
       // discoveredPeripherals.removeAll()
        disconnectFromPeripheral()
        self.dismiss(animated: true, completion: nil)
    }
    let imageView = UIImageView(image: UIImage(named: "dolphin"))
    func addImageView() {
        
            
            imageView.translatesAutoresizingMaskIntoConstraints = false
            scrollView.addSubview(imageView)

            // Set up image view layout constraints
            NSLayoutConstraint.activate([
                imageView.widthAnchor.constraint(equalToConstant: 300),
                imageView.heightAnchor.constraint(equalToConstant: 200),
                imageView.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
                imageView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 60 + 50), // 60 is the toolbar height, 50 is the distance from the toolbar
            ])
        }
    let statusView = UIView()
    let connectionStatusLabel = UILabel()
    let printerLabel = UILabel()
    var timer: Timer?
        var previousStatus: String?
    
    //checkbox
    
    //checkbox
   /*
    let checkboxView = UIView()
    let differLabel = UILabel()
    let checkboxImageView = UIImageView()
    var isChecked = false
    
    func checkDiffer()
    {
        checkboxView.translatesAutoresizingMaskIntoConstraints = false
        checkboxView.backgroundColor = UIColor.white
        checkboxView.layer.borderColor = UIColor.gray.cgColor
        checkboxView.layer.borderWidth = 1.0
        //setup border
        checkboxView.layer.cornerRadius = 10
        checkboxView.layer.masksToBounds = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(checkboxViewTapped))
        checkboxView.addGestureRecognizer(tapGesture)
        
        scrollView.addSubview(checkboxView)
        
        //differ
        differLabel.translatesAutoresizingMaskIntoConstraints = false
        //printerLabel.text = "Printer"
        differLabel.textAlignment = .left
        differLabel.text = languageFile.get_coloreffect(forLanguage: languageCode!)
        checkboxView.addSubview(differLabel)
        
        //checkbox
        
        checkboxImageView.translatesAutoresizingMaskIntoConstraints = false
            checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
            checkboxImageView.contentMode = .scaleAspectFit
            checkboxView.addSubview(checkboxImageView)
        
        
        NSLayoutConstraint.activate([
            checkboxView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            checkboxView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            checkboxView.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10), // 20 pixels above the bottom of the imageView
            checkboxView.heightAnchor.constraint(equalToConstant: 50 ),

           
            differLabel.leadingAnchor.constraint(equalTo: checkboxView.leadingAnchor, constant: 10),
            differLabel.centerYAnchor.constraint(equalTo: checkboxView.centerYAnchor),
/*
            connectionStatusLabel.trailingAnchor.constraint(equalTo: checkboxView.trailingAnchor, constant: -10),
            connectionStatusLabel.centerYAnchor.constraint(equalTo: checkboxView.centerYAnchor),
            */
            checkboxImageView.trailingAnchor.constraint(equalTo: checkboxView.trailingAnchor, constant: -10),
                    checkboxImageView.centerYAnchor.constraint(equalTo: checkboxView.centerYAnchor),
                    checkboxImageView.widthAnchor.constraint(equalToConstant: 25),
                    checkboxImageView.heightAnchor.constraint(equalToConstant: 25),
        ])
        
        
        let checkboxButton = UIButton()
            checkboxButton.addTarget(self, action: #selector(checkboxTapped), for: .touchUpInside)
            checkboxView.addSubview(checkboxButton)
        }
    @objc func checkboxViewTapped() {
        isChecked.toggle()
        print("jjjhhjj\(isChecked)")
        checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
    }
        @objc func checkboxTapped() {
            isChecked.toggle()
            print("jjjjj")
            checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
        }
    */
    //checkbox
    
    
    func checkDiffer()
    {
        
        checkboxView.translatesAutoresizingMaskIntoConstraints = false
        checkboxView.backgroundColor = UIColor.white
        checkboxView.layer.borderColor = UIColor.gray.cgColor
        checkboxView.layer.borderWidth = 1.0
        //setup border
        checkboxView.layer.cornerRadius = 10
        checkboxView.layer.masksToBounds = true
        
        
        //split
        //left sub
        let leftSubview = UIView()
        leftSubview.translatesAutoresizingMaskIntoConstraints = false
        leftSubview.backgroundColor = UIColor.white
        leftSubview.layer.borderColor = UIColor.white.cgColor
        leftSubview.layer.borderWidth = 1.0
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(checkboxViewTapped))
        leftSubview.addGestureRecognizer(tapGesture)
        
        //imageview
        //differ
        differLabel.translatesAutoresizingMaskIntoConstraints = false
        //printerLabel.text = "Printer"
        differLabel.textAlignment = .left
        differLabel.text = languageFile.get_coloreffect(forLanguage: languageCode!)
        leftSubview.addSubview(differLabel)
        //checkbox
        
        checkboxImageView.translatesAutoresizingMaskIntoConstraints = false
            checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
            checkboxImageView.contentMode = .scaleAspectFit
        leftSubview.addSubview(checkboxImageView)
        
        //right sub  view
        let rightSubview = UIView()
        
        rightSubview.translatesAutoresizingMaskIntoConstraints = false
        rightSubview.backgroundColor = UIColor.white
        rightSubview.layer.borderColor = UIColor.white.cgColor
        rightSubview.layer.borderWidth = 1.0
        let tapGesture1 = UITapGestureRecognizer(target: self, action: #selector(checkboxViewTapped1))
        rightSubview.addGestureRecognizer(tapGesture1)
        //
        plusLabel.translatesAutoresizingMaskIntoConstraints = false
        //printerLabel.text = "Printer"
        plusLabel.textAlignment = .left
        plusLabel.text =  languageFile.get_plusPrinter(forLanguage: languageCode!)
        rightSubview.addSubview(plusLabel)
        
        plusImageView.translatesAutoresizingMaskIntoConstraints = false
        plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
        plusImageView.contentMode = .scaleAspectFit
        rightSubview.addSubview(plusImageView)
        

        checkboxView.addSubview(leftSubview)
        checkboxView.addSubview(rightSubview)
        
        scrollView.addSubview(checkboxView)
        
        NSLayoutConstraint.activate([
            checkboxView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            checkboxView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            checkboxView.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10), // 20 pixels above the bottom of the imageView
            checkboxView.heightAnchor.constraint(equalToConstant: 50 ),
            leftSubview.leadingAnchor.constraint(equalTo: checkboxView.leadingAnchor),
                leftSubview.topAnchor.constraint(equalTo: checkboxView.topAnchor),
                leftSubview.bottomAnchor.constraint(equalTo: checkboxView.bottomAnchor),
                leftSubview.widthAnchor.constraint(equalTo: checkboxView.widthAnchor, multiplier: 0.5),
                
                rightSubview.leadingAnchor.constraint(equalTo: leftSubview.trailingAnchor),
                rightSubview.trailingAnchor.constraint(equalTo: checkboxView.trailingAnchor),
                rightSubview.topAnchor.constraint(equalTo: checkboxView.topAnchor),
                rightSubview.bottomAnchor.constraint(equalTo: checkboxView.bottomAnchor),
            
            differLabel.leadingAnchor.constraint(equalTo: leftSubview.leadingAnchor, constant: 10),
            differLabel.centerYAnchor.constraint(equalTo: leftSubview.centerYAnchor),
            
            checkboxImageView.trailingAnchor.constraint(equalTo: leftSubview.trailingAnchor, constant: -10),
                    checkboxImageView.centerYAnchor.constraint(equalTo: leftSubview.centerYAnchor),
                    checkboxImageView.widthAnchor.constraint(equalToConstant: 25),
                    checkboxImageView.heightAnchor.constraint(equalToConstant: 25),
            
            plusLabel.leadingAnchor.constraint(equalTo: rightSubview.leadingAnchor, constant: 10),
            plusLabel.centerYAnchor.constraint(equalTo: rightSubview.centerYAnchor),
            
            
            plusImageView.trailingAnchor.constraint(equalTo: rightSubview.trailingAnchor, constant: -10),
            plusImageView.centerYAnchor.constraint(equalTo: rightSubview.centerYAnchor),
            plusImageView.widthAnchor.constraint(equalToConstant: 25),
            plusImageView.heightAnchor.constraint(equalToConstant: 25),
           
           
        ])
        
        
        let checkboxButton = UIButton()
            checkboxButton.addTarget(self, action: #selector(checkboxTapped), for: .touchUpInside)
        leftSubview.addSubview(checkboxButton)
        
        let checkboxButton2 = UIButton()
        checkboxButton2.addTarget(self, action: #selector(checkboxTapped2), for: .touchUpInside)
        rightSubview.addSubview(checkboxButton2)
        
        
        
        }
    @objc func checkboxTapped2() {
        isChecked_plus.toggle()
        print("\(isChecked_plus)")
        plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
    }
    @objc func checkboxViewTapped1() {
        isChecked_plus.toggle()
        print("jjjhhjj\(isChecked_plus)")
        plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
    }
    @objc func checkboxViewTapped() {
        isChecked.toggle()
        print("jjjhhjj\(isChecked)")
     checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
    }
        @objc func checkboxTapped() {
            isChecked.toggle()
            print("jjjjj")
            checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
        }
    func checkDiffer2()
        {
            checkboxView.translatesAutoresizingMaskIntoConstraints = false
            checkboxView.backgroundColor = UIColor.white
            checkboxView.layer.borderColor = UIColor.gray.cgColor
            checkboxView.layer.borderWidth = 1.0
            //setup border
            checkboxView.layer.cornerRadius = 10
            checkboxView.layer.masksToBounds = true
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(checkboxViewTapped))
            checkboxView.addGestureRecognizer(tapGesture)
            
            scrollView.addSubview(checkboxView)
            
            //differ
            differLabel.translatesAutoresizingMaskIntoConstraints = false
            //printerLabel.text = "Printer"
            differLabel.textAlignment = .left
            differLabel.text = languageFile.get_coloreffect(forLanguage: languageCode!)
            checkboxView.addSubview(differLabel)
            
            //checkbox
            
            checkboxImageView.translatesAutoresizingMaskIntoConstraints = false
                checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
                checkboxImageView.contentMode = .scaleAspectFit
                checkboxView.addSubview(checkboxImageView)
            
            
            NSLayoutConstraint.activate([
                checkboxView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
                checkboxView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
                checkboxView.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10), // 20 pixels above the bottom of the imageView
                checkboxView.heightAnchor.constraint(equalToConstant: 50 ),

               
                differLabel.leadingAnchor.constraint(equalTo: checkboxView.leadingAnchor, constant: 10),
                differLabel.centerYAnchor.constraint(equalTo: checkboxView.centerYAnchor),
    /*
                connectionStatusLabel.trailingAnchor.constraint(equalTo: checkboxView.trailingAnchor, constant: -10),
                connectionStatusLabel.centerYAnchor.constraint(equalTo: checkboxView.centerYAnchor),
                */
                checkboxImageView.trailingAnchor.constraint(equalTo: checkboxView.trailingAnchor, constant: -10),
                        checkboxImageView.centerYAnchor.constraint(equalTo: checkboxView.centerYAnchor),
                        checkboxImageView.widthAnchor.constraint(equalToConstant: 25),
                        checkboxImageView.heightAnchor.constraint(equalToConstant: 25),
            ])
            
            
            let checkboxButton = UIButton()
                checkboxButton.addTarget(self, action: #selector(checkboxTapped), for: .touchUpInside)
                checkboxView.addSubview(checkboxButton)
            }
//status
    
    func addStatusView() {
       
        statusView.translatesAutoresizingMaskIntoConstraints = false
        statusView.backgroundColor = UIColor.white
        statusView.layer.borderColor = UIColor.gray.cgColor
        statusView.layer.borderWidth = 1.0
        //setup border
        statusView.layer.cornerRadius = 10
        statusView.layer.masksToBounds = true
        
        scrollView.addSubview(statusView)

        
        printerLabel.translatesAutoresizingMaskIntoConstraints = false
        //printerLabel.text = "Printer"
        printerLabel.textAlignment = .left
        printerLabel.text = languageFile.getPrinter(forLanguage: languageCode!)
        
        

        
        connectionStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        //connectionStatusLabel.text = "Not Connected"
        connectionStatusLabel.textAlignment = .right
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(statusViewTapped))
            statusView.addGestureRecognizer(tapGesture)
        statusView.addSubview(printerLabel)
        statusView.addSubview(connectionStatusLabel)
        //checking status
       /*
        let key = "myTextKey"
        if let retrievedText = retrieveTextFromUserDefaults(key: key) {
            let printcopyhex = "#135713" // Replace with your hex color
                   let buttonColorhex = UIColor(hex: printcopyhex)
            print("Retrieved Text: \(retrievedText)")
            printerLabel.text = retrievedText
            connectionStatusLabel.text = "Connected"
            connectionStatusLabel.textColor = buttonColorhex
            let attributedString = NSMutableAttributedString()
            // Create an image part
            let imageAttachment = NSTextAttachment()
            imageAttachment.image = UIImage(named: "bluetoothshow")?.withRenderingMode(.alwaysTemplate) // Replace with the name of your image
            imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20) // Adjust the bounds as needed
            let imagePart = NSAttributedString(attachment: imageAttachment)
            attributedString.append(imagePart)
            // Create a text part
            let textPart = NSAttributedString(string: "Connected ", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 14), NSAttributedString.Key.foregroundColor: buttonColorhex])
            attributedString.append(textPart)

           

            // Set the attributed string to the label
            connectionStatusLabel.attributedText = attributedString
            connectionStatusLabel.tintColor = buttonColorhex
        } else {
            let printcopyhex = "#FF0000" // Replace with your hex color
                   let buttonColorhex = UIColor(hex: printcopyhex)
            print("Text not found in UserDefaults.")
           
            connectionStatusLabel.text = "Not Connected"
            connectionStatusLabel.textColor = buttonColorhex
            let attributedString = NSMutableAttributedString()
            // Create an image part
            let imageAttachment = NSTextAttachment()
            imageAttachment.image = UIImage(named: "bluetoothshow")?.withRenderingMode(.alwaysTemplate) // Replace with the name of your image
            imageAttachment.bounds = CGRect(x: 0, y: -4, width: 20, height: 20) // Adjust the bounds as needed
            let imagePart = NSAttributedString(attachment: imageAttachment)
            attributedString.append(imagePart)
            // Create a text part
            let textPart = NSAttributedString(string: "Not Connected", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 14), NSAttributedString.Key.foregroundColor: buttonColorhex])
            attributedString.append(textPart)
            // Set the attributed string to the label
            connectionStatusLabel.attributedText = attributedString
            connectionStatusLabel.tintColor = buttonColorhex
        }
        */
        updateConnectionStatus()

        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateConnectionStatus), userInfo: nil, repeats: true)
        
        
        //checking status

        // Set up status view layout constraints with left and right margins of 8 pixels
        NSLayoutConstraint.activate([
            statusView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            statusView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            statusView.topAnchor.constraint(equalTo: checkboxView.bottomAnchor, constant: 10), // 20 pixels above the bottom of the imageView
            statusView.heightAnchor.constraint(equalToConstant: 50 ),

            printerLabel.leadingAnchor.constraint(equalTo: statusView.leadingAnchor, constant: 10),
            printerLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),

            connectionStatusLabel.trailingAnchor.constraint(equalTo: statusView.trailingAnchor, constant: -10),
            connectionStatusLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
        ])
    }
    @objc func updateConnectionStatus() {
        let key = "myTextKey"

        if let retrievedText = retrieveTextFromUserDefaults(key: key) {
            let printcopyhex = "#135713" // Replace with your hex color
            let buttonColorhex = UIColor(hex: printcopyhex)

            printerLabel.text = retrievedText
            connectionStatusLabel.text = languageFile.getConnetced(forLanguage: languageCode!)
            connectionStatusLabel.textColor = buttonColorhex

            let attributedString = NSMutableAttributedString()
            let imageAttachment = NSTextAttachment()
            imageAttachment.image = UIImage(named: "bluetooth_2")?.withRenderingMode(.alwaysTemplate)
            imageAttachment.bounds = CGRect(x: 0, y: -4, width: 25, height: 30)
            let imagePart = NSAttributedString(attachment: imageAttachment)
            attributedString.append(imagePart)

            let textPart = NSAttributedString(string: "\(languageFile.getConnetced(forLanguage: languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 18), NSAttributedString.Key.foregroundColor: buttonColorhex])
            attributedString.append(textPart)

            connectionStatusLabel.attributedText = attributedString
            connectionStatusLabel.tintColor = buttonColorhex

            // Update the previous status
            previousStatus = "\(languageFile.getConnetced(forLanguage: languageCode!))"
        } else {
          /*
           let printcopyhex = "#FF0000" // Replace with your hex color
           let buttonColorhex = UIColor(hex: printcopyhex)

           if previousStatus != "Not Connected" {
               // Only update if the status has changed
               connectionStatusLabel.text = "Not Connected"
               connectionStatusLabel.textColor = buttonColorhex

               let attributedString = NSMutableAttributedString()
               let imageAttachment = NSTextAttachment()
               imageAttachment.image = UIImage(named: "bluetooth_2")?.withRenderingMode(.alwaysTemplate)
               imageAttachment.bounds = CGRect(x: 0, y: -4, width: 25, height: 25)
               let imagePart = NSAttributedString(attachment: imageAttachment)
               attributedString.append(imagePart)

               let textPart = NSAttributedString(string: "Not Connected", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 12), NSAttributedString.Key.foregroundColor: buttonColorhex])
               attributedString.append(textPart)

               connectionStatusLabel.attributedText = attributedString
               connectionStatusLabel.tintColor = buttonColorhex

               // Update the previous status
               previousStatus = "Not Connected"
           }
           */
            
            let printcopyhex = "#FF0000" // Replace with your hex color
            let buttonColorhex = UIColor(hex: printcopyhex)

            if previousStatus != "\(languageFile.getNotConnected(forLanguage: languageCode!))" {
                // Only update if the status has changed
                connectionStatusLabel.text = "\(languageFile.getNotConnected(forLanguage: languageCode!))"
                connectionStatusLabel.textColor = buttonColorhex

                let attributedString = NSMutableAttributedString()

                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "bluetooth_2")?.withRenderingMode(.alwaysTemplate)
                imageAttachment.bounds = CGRect(x: 0, y: -4, width: 25, height: 30)
                let imagePart = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imagePart)

                // Adjust the baseline offset for proper vertical alignment
                let baselineOffset: CGFloat = 2.0
                let textPart = NSAttributedString(string: "\(languageFile.getNotConnected(forLanguage: languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 18), NSAttributedString.Key.foregroundColor: buttonColorhex, NSAttributedString.Key.baselineOffset: baselineOffset])
                attributedString.append(textPart)

                connectionStatusLabel.attributedText = attributedString
                connectionStatusLabel.tintColor = buttonColorhex

                // Update the previous status
                previousStatus = "\(languageFile.getNotConnected(forLanguage: languageCode!))"
            }

        }
    }

   


    @objc func statusViewTapped() {
        // Handle the tap gesture on the statusView
        //print("KKKK")
        //print(languageCode)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let secondController = storyboard.instantiateViewController(withIdentifier: "esc_table") as! TableviewForEscController
        secondController.languageCode = languageCode
        present(secondController, animated: true, completion: nil)
    }
    //print copy
    let additionalView = UIView()
    let countTextField = UITextField()
    var labelText  = ""
    func addAdditionalView() {
        additionalView.translatesAutoresizingMaskIntoConstraints = false
        additionalView.backgroundColor = UIColor.white
        additionalView.layer.borderColor = UIColor.gray.cgColor
        additionalView.layer.borderWidth = 1.0
        additionalView.layer.cornerRadius = 10
        additionalView.layer.masksToBounds = true
        scrollView.addSubview(additionalView)

        let printCopyLabel = UILabel()
        printCopyLabel.translatesAutoresizingMaskIntoConstraints = false
        printCopyLabel.text = "\(languageFile.getPrint_Copy(forLanguage: languageCode!))"
        printCopyLabel.textAlignment = .left

        let decreaseButton = UIButton(type: .system)
        decreaseButton.translatesAutoresizingMaskIntoConstraints = false
        decreaseButton.setTitle("-", for: .normal)
        decreaseButton.backgroundColor = UIColor.gray
        decreaseButton.layer.cornerRadius = 10.0
        decreaseButton.layer.masksToBounds = true
        decreaseButton.setTitleColor(UIColor.white, for: .normal)
        decreaseButton.addTarget(self, action: #selector(decreaseButtonTapped), for: .touchUpInside)

        
        countTextField.translatesAutoresizingMaskIntoConstraints = false
        countTextField.text = "1"
        countTextField.textAlignment = .center
        countTextField.backgroundColor = UIColor.white
        countTextField.textColor = UIColor.black
        countTextField.delegate = self
        countTextField.keyboardType = .default
        countTextField.returnKeyType = .done
        countTextField.isEnabled = true

        let increaseButton = UIButton(type: .system)
        increaseButton.translatesAutoresizingMaskIntoConstraints = false
        increaseButton.setTitle("+", for: .normal)
        increaseButton.backgroundColor = UIColor.gray
        increaseButton.setTitleColor(UIColor.white, for: .normal)
        increaseButton.layer.cornerRadius = 10.0
        increaseButton.layer.masksToBounds = true
        increaseButton.addTarget(self, action: #selector(increaseButtonTapped), for: .touchUpInside)

        additionalView.addSubview(printCopyLabel)
        additionalView.addSubview(decreaseButton)
        additionalView.addSubview(countTextField)
        additionalView.addSubview(increaseButton)

        // Set up additional view layout constraints
        NSLayoutConstraint.activate([
            additionalView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            additionalView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            additionalView.topAnchor.constraint(equalTo: statusView.bottomAnchor, constant: 10), // 20 pixels below the statusView
            additionalView.heightAnchor.constraint(equalToConstant: 50),

            printCopyLabel.leadingAnchor.constraint(equalTo: additionalView.leadingAnchor, constant: 10),
            printCopyLabel.centerYAnchor.constraint(equalTo: additionalView.centerYAnchor),

            decreaseButton.leadingAnchor.constraint(equalTo: printCopyLabel.trailingAnchor, constant: 10),
            decreaseButton.centerYAnchor.constraint(equalTo: additionalView.centerYAnchor),
            decreaseButton.widthAnchor.constraint(equalToConstant: 40),
            decreaseButton.heightAnchor.constraint(equalToConstant: 40),

            countTextField.leadingAnchor.constraint(equalTo: decreaseButton.trailingAnchor, constant: 10),
            countTextField.centerYAnchor.constraint(equalTo: additionalView.centerYAnchor),
            countTextField.widthAnchor.constraint(equalToConstant: 40),
            countTextField.heightAnchor.constraint(equalToConstant: 40),

            increaseButton.leadingAnchor.constraint(equalTo: countTextField.trailingAnchor, constant: 10),
            increaseButton.trailingAnchor.constraint(equalTo: additionalView.trailingAnchor, constant: -10),
            increaseButton.centerYAnchor.constraint(equalTo: additionalView.centerYAnchor),
            increaseButton.widthAnchor.constraint(equalToConstant: 40),
            increaseButton.heightAnchor.constraint(equalToConstant: 40),
        ])
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            // Dismiss the keyboard when the "Done" key is pressed
        countTextField.resignFirstResponder()
        //speedTextField.resignFirstResponder()
       
            return true
        }
    @objc func decreaseButtonTapped() {
        // Handle decrease button tap
    //    print("Decrease button tapped")
        print_copy_minus_func()
    }

    @objc func increaseButtonTapped() {
        // Handle increase button tap
      //  print("Increase button tapped")
        print_copy_plus_func()
    }
    func print_copy_plus_func(){
        //print("hellow")
        labelText = countTextField.text!
       
        if let intValue2 = Int(labelText) {
            // The conversion was successful, and intValue now contains the integer value.
           // print("Integer value: \(intValue2)")
            if(intValue2 >= 100){
                
            }
            else
            {
                let  minus: Int = intValue2 + 1
                countTextField.text = String(minus)
            }
        } else {
            // The conversion failed. The string does not represent a valid integer.
            //print("Conversion to Int failed")
        }
        
    }
    func print_copy_minus_func(){
       // print("hellow")
        labelText = countTextField.text!
      // print(labelText)
        if let intValue = Int(labelText) {
            // The conversion was successful, and intValue now contains the integer value.
          //  print("Integer value: \(intValue)")
            if(intValue <= 1)
            {
               SPIndicator.present(title: "\(languageFile.getPrint_Copy(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Copy_min_message(forLanguage: languageCode!))", preset: .done, from: .bottom)
            }
            else
            {
                let  minus: Int = intValue - 1
                countTextField.text = String(minus)
            }
        } else {
            // The conversion failed. The string does not represent a valid integer.
          //  print("Conversion to Int failed")
        }
    }
    
    //print density
    let densityView = UIView()
    let valueLabel = UILabel()
    let densitySlider = UISlider()
    
    func addDensityView() {

        densityView.translatesAutoresizingMaskIntoConstraints = false
        densityView.backgroundColor = UIColor.white
        densityView.layer.borderColor = UIColor.gray.cgColor
        densityView.layer.borderWidth = 1.0
        densityView.layer.cornerRadius = 10
        densityView.layer.masksToBounds = true
        scrollView.addSubview(densityView)

        let printDensityLabel = UILabel()
        printDensityLabel.translatesAutoresizingMaskIntoConstraints = false
        printDensityLabel.text = "\(languageFile.getPrint_density(forLanguage: languageCode!))"
        printDensityLabel.textAlignment = .left
        printDensityLabel.widthAnchor.constraint(equalToConstant: 100).isActive = true // Set the width to 100

        let printcopyhex = "#80cbc4" // Replace with your hex color
        let buttonColorhex = UIColor(hex: printcopyhex)
        densitySlider.translatesAutoresizingMaskIntoConstraints = false
        densitySlider.minimumValue = 0
        densitySlider.maximumValue = 20
        densitySlider.value = 14
        densitySlider.minimumTrackTintColor = buttonColorhex
        densitySlider.addTarget(self, action: #selector(densitySliderValueChanged(_:)), for: .valueChanged)

        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.text = "14"
        valueLabel.textAlignment = .center

        densityView.addSubview(printDensityLabel)
        densityView.addSubview(densitySlider)
        densityView.addSubview(valueLabel)

        // Set up density view layout constraints
        NSLayoutConstraint.activate([
            densityView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            densityView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            densityView.topAnchor.constraint(equalTo: additionalView.bottomAnchor, constant: 10), // 20 pixels below the additionalView
            densityView.heightAnchor.constraint(equalToConstant: 50),

            printDensityLabel.leadingAnchor.constraint(equalTo: densityView.leadingAnchor, constant: 10),
            printDensityLabel.centerYAnchor.constraint(equalTo: densityView.centerYAnchor),

            densitySlider.leadingAnchor.constraint(equalTo: printDensityLabel.trailingAnchor, constant: 40), // Position 40 points to the right
            densitySlider.widthAnchor.constraint(equalToConstant: 100), // Set the width to 100
            densitySlider.centerYAnchor.constraint(equalTo: densityView.centerYAnchor),
            densitySlider.heightAnchor.constraint(equalToConstant: 40),

            valueLabel.trailingAnchor.constraint(equalTo: densityView.trailingAnchor, constant: -10), // Position 10 points to the left from the right
            valueLabel.centerYAnchor.constraint(equalTo: densityView.centerYAnchor),
            valueLabel.widthAnchor.constraint(equalToConstant: 40),
            valueLabel.heightAnchor.constraint(equalToConstant: 40),
        ])
    }

    @objc func densitySliderValueChanged(_ sender: UISlider) {
        let value = Int(sender.value)
        valueLabel.text = "\(value)"
    }
    //print speed
    let printSpeedView = UIView()
    let speedTextField = UITextField()
    func addPrintSpeedView() {
        
        printSpeedView.translatesAutoresizingMaskIntoConstraints = false
        printSpeedView.backgroundColor = UIColor.white
        printSpeedView.layer.borderColor = UIColor.gray.cgColor
        printSpeedView.layer.borderWidth = 1.0
        printSpeedView.layer.cornerRadius = 10
        printSpeedView.layer.masksToBounds = true
        scrollView.addSubview(printSpeedView)

        let printSpeedLabel = UILabel()
        printSpeedLabel.translatesAutoresizingMaskIntoConstraints = false
        printSpeedLabel.text = "\(languageFile.getPrint_speed(forLanguage: languageCode!))"
        printSpeedLabel.textAlignment = .left

        let decreaseSpeedButton = UIButton(type: .system)
        decreaseSpeedButton.translatesAutoresizingMaskIntoConstraints = false
        decreaseSpeedButton.setTitle("-", for: .normal)
        decreaseSpeedButton.backgroundColor = UIColor.gray
        decreaseSpeedButton.layer.cornerRadius = 10
        decreaseSpeedButton.layer.masksToBounds = true
        decreaseSpeedButton.setTitleColor(UIColor.white, for: .normal)
        decreaseSpeedButton.addTarget(self, action: #selector(decreaseButtonTapped_speed), for: .touchUpInside)

      
        speedTextField.translatesAutoresizingMaskIntoConstraints = false
        speedTextField.text = "3"
        speedTextField.isEnabled = false
        speedTextField.textAlignment = .center
        speedTextField.backgroundColor = UIColor.white
        speedTextField.textColor = UIColor.black
        speedTextField.delegate = self
        speedTextField.keyboardType = .default
        speedTextField.returnKeyType = .done
        speedTextField.isEnabled = false

        let increaseSpeedButton = UIButton(type: .system)
        increaseSpeedButton.translatesAutoresizingMaskIntoConstraints = false
        increaseSpeedButton.setTitle("+", for: .normal)
        increaseSpeedButton.backgroundColor = UIColor.gray
        increaseSpeedButton.layer.cornerRadius = 10
        increaseSpeedButton.layer.masksToBounds = true
        increaseSpeedButton.setTitleColor(UIColor.white, for: .normal)
        increaseSpeedButton.addTarget(self, action: #selector(increaseButtonTapped_speed), for: .touchUpInside)

        printSpeedView.addSubview(printSpeedLabel)
        printSpeedView.addSubview(decreaseSpeedButton)
        printSpeedView.addSubview(speedTextField)
        printSpeedView.addSubview(increaseSpeedButton)

        // Set up print speed view layout constraints
        NSLayoutConstraint.activate([
            printSpeedView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            printSpeedView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            printSpeedView.topAnchor.constraint(equalTo: densityView.bottomAnchor, constant: 10), // 20 pixels below the densityView
            printSpeedView.heightAnchor.constraint(equalToConstant: 50),

            printSpeedLabel.leadingAnchor.constraint(equalTo: printSpeedView.leadingAnchor, constant: 10),
            printSpeedLabel.centerYAnchor.constraint(equalTo: printSpeedView.centerYAnchor),

            decreaseSpeedButton.leadingAnchor.constraint(equalTo: printSpeedLabel.trailingAnchor, constant: 10),
            decreaseSpeedButton.centerYAnchor.constraint(equalTo: printSpeedView.centerYAnchor),
            decreaseSpeedButton.widthAnchor.constraint(equalToConstant: 40),
            decreaseSpeedButton.heightAnchor.constraint(equalToConstant: 40),

            speedTextField.leadingAnchor.constraint(equalTo: decreaseSpeedButton.trailingAnchor, constant: 10),
            speedTextField.centerYAnchor.constraint(equalTo: printSpeedView.centerYAnchor),
            speedTextField.widthAnchor.constraint(equalToConstant: 40),
            speedTextField.heightAnchor.constraint(equalToConstant: 40),

            increaseSpeedButton.leadingAnchor.constraint(equalTo: speedTextField.trailingAnchor, constant: 10),
            increaseSpeedButton.trailingAnchor.constraint(equalTo: printSpeedView.trailingAnchor, constant: -10),
            increaseSpeedButton.centerYAnchor.constraint(equalTo: printSpeedView.centerYAnchor),
            increaseSpeedButton.widthAnchor.constraint(equalToConstant: 40),
            increaseSpeedButton.heightAnchor.constraint(equalToConstant: 40),
        ])
    }
    @objc func decreaseButtonTapped_speed() {
       
        print_speed_minus_func()
      
    }
    @objc func increaseButtonTapped_speed() {
        // Handle increase button tap
        print_speed_plus_func()
       
    }
    var print_speedText = ""
    func  print_speed_minus_func(){
       
        print_speedText = speedTextField.text!
       print(print_speedText)
        if let intValue = Int(print_speedText) {
           
            if(intValue <= 1)
            {
                SPIndicator.present(title: "\(languageFile.getPrint_speed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_speed_min(forLanguage: languageCode!))", preset: .done, from: .bottom)
            }
            else
            {
                let  minus: Int = intValue - 1
                speedTextField.text = String(minus)
            }
        } else {
          
            //print("Conversion to Int failed")
        }
     
     }
     func print_speed_plus_func(){
         
         print_speedText = speedTextField.text!
        print(print_speedText)
         if let intValue2 = Int(print_speedText) {
             
            
             if(intValue2 >= 6){
                SPIndicator.present(title: "\(languageFile.getPrint_speed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_speed_max(forLanguage: languageCode!))", preset: .done, from: .bottom)
             }
             else
             {
                 let  minus: Int = intValue2 + 1
                 speedTextField.text = String(minus)
             }
         } else {
           //  print("Conversion to Int failed")
         }
     }
    //contract view
    let contrastView = UIView()
    let selectContrastLabel = UILabel()

    func addContrastView() {
        contrastView.translatesAutoresizingMaskIntoConstraints = false
        contrastView.backgroundColor = UIColor.white
        contrastView.layer.borderColor = UIColor.gray.cgColor
        contrastView.layer.borderWidth = 1.0
        contrastView.layer.cornerRadius = 10
        contrastView.layer.masksToBounds = true
        scrollView.addSubview(contrastView)
        //tap guester on view
        let tapGesture2 = UITapGestureRecognizer(target: self, action: #selector(selectContrastLabelTapped_view))
        contrastView.isUserInteractionEnabled = true
        contrastView.addGestureRecognizer(tapGesture2)
        //tap guester

        let contrastLabel = UILabel()
        contrastLabel.translatesAutoresizingMaskIntoConstraints = false
        contrastLabel.text = languageFile.getConstract(forLanguage: languageCode!)
        contrastLabel.textAlignment = .left

        selectContrastLabel.translatesAutoresizingMaskIntoConstraints = false
        selectContrastLabel.text = "180"
        selectContrastLabel.textAlignment = .right

        // Add a tap gesture recognizer to the label
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(selectContrastLabelTapped))
        selectContrastLabel.isUserInteractionEnabled = true
        selectContrastLabel.addGestureRecognizer(tapGesture)

        contrastView.addSubview(contrastLabel)
        contrastView.addSubview(selectContrastLabel)

        // Set up contrast view layout constraints
        NSLayoutConstraint.activate([
            contrastView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            contrastView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            contrastView.topAnchor.constraint(equalTo: printSpeedView.bottomAnchor, constant: 10), // 20 pixels below the printSpeedView
            contrastView.heightAnchor.constraint(equalToConstant: 50),

            contrastLabel.leadingAnchor.constraint(equalTo: contrastView.leadingAnchor, constant: 10),
            contrastLabel.centerYAnchor.constraint(equalTo: contrastView.centerYAnchor),

            selectContrastLabel.trailingAnchor.constraint(equalTo: contrastView.trailingAnchor, constant: -10),
            selectContrastLabel.centerYAnchor.constraint(equalTo: contrastView.centerYAnchor),
        ])
    }
    @objc func selectContrastLabelTapped_view() {
        // Code to be executed when the label is tapped
        pickerView.isHidden = false
               toolbar.isHidden = false
        setupPickerView()
        setupToolbarPickewr()
       // print("Select Contrast Label tapped")
    }
    // Handle tap gesture on the label
    @objc func selectContrastLabelTapped() {
        // Code to be executed when the label is tapped
        pickerView.isHidden = false
               toolbar.isHidden = false
        setupPickerView()
        setupToolbarPickewr()
      //  print("Select Contrast Label tapped")
    }

    

        // MARK: - UIPickerViewDataSource and UIPickerViewDelegate Methods

        func numberOfComponents(in pickerView: UIPickerView) -> Int {
            return 1
        }

        func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
            return listofconstract.count
        }

        func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
            return listofconstract[row]
        }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedOption = listofconstract[row]
       // selectContrastLabel.text = listofconstract[row]
        if let defaultIndex = listofconstract.firstIndex(of: listofconstract[row]) {
                    pickerView.selectRow(defaultIndex, inComponent: 0, animated: false)
                }
        
        }

        
    let hexColor = "#004368" // Replace with your hex color
    var activityIndicator: UIActivityIndicatorView!

    func addPrintButton() {
        let buttonColor = UIColor(hex: hexColor)
        let printButton = UIButton(type: .system)
        printButton.translatesAutoresizingMaskIntoConstraints = false
        printButton.setTitle("\(languageFile.getPrint(forLanguage: languageCode!))", for: .normal)
        printButton.backgroundColor = buttonColor // You can set the desired background color
        printButton.setTitleColor(UIColor.white, for: .normal)
        printButton.layer.cornerRadius = 10.0
        printButton.addTarget(self, action: #selector(printButtonTapped), for: .touchUpInside)
        scrollView.addSubview(printButton)

        // Set up print button layout constraints
        NSLayoutConstraint.activate([
            printButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            printButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            printButton.topAnchor.constraint(equalTo: contrastView.bottomAnchor, constant: 10), // 20 pixels below the contrastView
            printButton.heightAnchor.constraint(equalToConstant: 50),
        ])
        
    }
    
    func loopp(){
        for index in 1...5000 {
            // Your loop logic here
            
            // Check if the index is 50
            if index == 5000 {
                // Dismiss the loading indicator
                DispatchQueue.main.async {
                    SVProgressHUD.dismiss()
                }
            }
        }
    }
    func end(){
       

        DispatchQueue.global().async {
            // Your asynchronous code...

            // Simulate work being done
            Thread.sleep(forTimeInterval: 1.0)

            // When the operation completes, dismiss the loading indicator
            DispatchQueue.main.async {
                SVProgressHUD.dismiss()

                // After a delay, show the loading indicator again
                
            }
        }
    }
    func startLoading() {
           SVProgressHUD.show(withStatus: "Printing")
     
       
       }

       func startLoadingAgain() {
           SVProgressHUD.show(withStatus: "Loading")

           // Simulate an asynchronous task
           DispatchQueue.global().async {
               // Your asynchronous code...

               // Simulate work being done
               Thread.sleep(forTimeInterval: 3.0)

               // When the operation completes, dismiss the loading indicator
               DispatchQueue.main.async {
                   SVProgressHUD.dismiss()
               }
           }
       }

    @objc func printButtonTapped() {
        // Handle print button tap
        self.startLoading()
        var sourceString = "Rishad jkewgewkjfgbewkgfkuegw 2873e4826482"

        var sourceBuffer = Array(sourceString.utf8)

        // Convert Data to [UInt8]
        var uint8Array = sourceBuffer
        print(uint8Array)

        // compress
        
        


        
        //============
        
        
        
       
        
        
        //============

        
        
        
         print("HHHHHHH")
        
         let printCopyValue = countTextField.text
         let densityValue = valueLabel.text
         let printerSpeedValue = speedTextField.text
         let  constract_value = selectContrastLabel.text
        
         let key = "myTextKey"
         let deviceuuid_key = "deviceuuid"
        
         
         
         if let BEAN_NAME = retrieveTextFromUserDefaults(key: key) {
             if let storedPeripheralUUID = retrieveTextFromUserDefaults(key: deviceuuid_key)
             {
                 if let foundPeripheral = discoveredPeripherals.first(where: { $0.identifier.uuidString == storedPeripheralUUID }) {
                    
                    
                     // Peripheral with the specified name found
                     // You can now use foundPeripheral for further actions
                    //disconnectFromPeripheral()
                     self.peripheral = foundPeripheral
                     if self.peripheral.state == .disconnected {
                         self.peripheral = foundPeripheral
                         self.peripheral = foundPeripheral
                         
                         //disconnectFromPeripheral11(found: foundPeripheral)
                         self.peripheral.delegate = self

                         self.centralManager.connect(self.peripheral, options: nil)
                      //   print("NOO")
                     }
                     else{
                         
                         //print("yes")
                         self.peripheral = foundPeripheral
                         //disconnectFromPeripheral11(found: foundPeripheral)
                         self.peripheral.delegate = self

                         self.centralManager.connect(self.peripheral, options: nil)
                     }
                     
                     saveTextToUserDefaults(text: printCopyValue!, key: "print_copy")
                     saveTextToUserDefaults(text: densityValue!, key: "Density")
                     saveTextToUserDefaults(text: printerSpeedValue!, key: "printer_speed")
                     saveTextToUserDefaults(text: constract_value!, key: "constract")
                     //saveTextToUserDefaults(text: constract_value!, key: "constract")
                     if (isChecked_plus == true)
                     {
                         saveTextToUserDefaults(text: "1", key: "plus")
                     }
                     else{
                         saveTextToUserDefaults(text: "0", key: "plus")
                     }
                     //deff
                     
                     if (isChecked == true)
                     {
                         saveTextToUserDefaults(text: "1", key: "deff")
                     }
                     else{
                         saveTextToUserDefaults(text: "0", key: "deff")
                     }
                     
                   //  print("Found\(foundPeripheral)")
                 } else {
                     self.end()
                     // Peripheral with the specified name not found
                    // print("Peripheral with name \(BEAN_NAME) not found.")
                    SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(BEAN_NAME) \(languageFile.getPrint_Failed_message(forLanguage: languageCode!))", preset: .error, from: .bottom)
                 }
             }
             else{
                 self.end()
               //  print("Text not found in UserDefaults.")
                 SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
             }
            
             
         } else {
             self.end()
             //print("Text not found in UserDefaults.")
             SPIndicator.present(title: "\(languageFile.getPrint_Failed(forLanguage: languageCode!))", message: "\(languageFile.getPrint_Failed_message_2(forLanguage: languageCode!))", preset: .error, from: .bottom)
         }
        
    }
    //bluetooth
    //pickerview
    let toolbar = UIToolbar()
       let pickerView = UIPickerView()

   
       var selectedOption: String? = "180"
    
    func setupPickerView() {
        pickerView.backgroundColor = .white
        pickerView.dataSource = self
        pickerView.delegate = self

        view.addSubview(pickerView)

        pickerView.translatesAutoresizingMaskIntoConstraints = false
        pickerView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        pickerView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        pickerView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true // Stick to the bottom
        pickerView.heightAnchor.constraint(equalToConstant: 200).isActive = true // Set the height of the UIPickerView
        
        
        if let defaultIndex = listofconstract.firstIndex(of: selectedOption!) {
                    pickerView.selectRow(defaultIndex, inComponent: 0, animated: false)
                }
        
    }
    
    func setupToolbarPickewr() {
        toolbar.barStyle = .default
        toolbar.sizeToFit()

        let cancelButton = UIBarButtonItem(title: "\(languageFile.getCancel(forLanguage: languageCode!))", style: .plain, target: self, action: #selector(cancelButtonTapped))
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let selectButton = UIBarButtonItem(title: "\(languageFile.getSelect(forLanguage: languageCode!))", style: .done, target: self, action: #selector(selectButtonTapped))

        toolbar.setItems([cancelButton, flexibleSpace, selectButton], animated: true)

        view.addSubview(toolbar)

        toolbar.translatesAutoresizingMaskIntoConstraints = false
        toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        toolbar.bottomAnchor.constraint(equalTo: pickerView.topAnchor, constant: -0).isActive = true // 20px above the UIPickerView
    }
    @objc func cancelButtonTapped() {
        pickerView.isHidden = true
               toolbar.isHidden = true
    }

    @objc func selectButtonTapped() {
       
        
        if let selectedOption = selectedOption {
                   // print("Selected Option: \(selectedOption)")
                    selectContrastLabel.text = selectedOption
                }

        pickerView.isHidden = true
               toolbar.isHidden = true
        //dismiss(animated: true, completion: nil)
    }
    func disconnectFromPeripheral() {
        if let peripheral = peripheral {
            centralManager?.cancelPeripheralConnection(peripheral)
        }
    }
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        self.end()
        isMyPeripheralConected = false //when connected change to true
        var statusMessage = "Disconnected from device: " + BEAN_NAME.description
        print("Disconnected \(peripheral.name ?? "Unknown Peripheral")")
        let  hh =  "Disconnected \(peripheral.name ?? "Unknown Peripheral")"
        //SPIndicator.present(title: "Disconnected", message: hh, preset: .done, from: .bottom)
        
    }

    }


