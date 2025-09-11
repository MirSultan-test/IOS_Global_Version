//
//  PDFFullViewController.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import UIKit

//
//  PDFFullViewController.swift
//  BluetoothChecking
//
//  Created by sang on 8/2/24.
//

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



class PDFFullViewController: UIViewController , CBCentralManagerDelegate, CBPeripheralDelegate , UIScrollViewDelegate ,UITextFieldDelegate, UIPickerViewDataSource, UIPickerViewDelegate{
    let scrollView: UIScrollView = {
            let scrollView = UIScrollView()
            scrollView.translatesAutoresizingMaskIntoConstraints = false
            return scrollView
        }()
    var allpdfimages: [Data] = []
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
    var rotationDegree: Int?
    var imageWidth: Int?
    var imageHeight: Int?
    var printterType: String?
    var printercategory: String?
    var howmanycopies: Int?
    var howmuchprintspeed: Int?
    var howmuchdensity: Int?
    var constract_value_get: Double?
    var languageCode:String?
    var currentIndex = 0
        var timer: Timer?
    //new
    let service333 = "49535343-FE7D-4AE5-8FA9-9FAFD205E455".uppercased()
    let  char  = "49535343-8841-43F4-A8D4-ECBE34729BB3"
    
    var peripheralDelegate: CBCentralManagerDelegate!
    
    var manager : CBCentralManager!
    var myBluetoothPeripheral : CBPeripheral!
    var myCharacteristic : CBCharacteristic!
    
    var isMyPeripheralConnected = false
    let languageFile = LanguageFile()
    
    //veriable
    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    let label: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textColor = .black
        label.font = UIFont.systemFont(ofSize: 12)
        return label
    }()
    
    let checkboxView = UIView()
    let differLabel = UILabel()
    let checkboxImageView = UIImageView()
    var isChecked = false
    //secondview
    let plusLabel = UILabel()
    let plusImageView = UIImageView()
    var isChecked_plus = false
    
    let statusView = UIView()
    let connectionStatusLabel = UILabel()
    let printerLabel = UILabel()
    
        var previousStatus: String?
    //print copy
    let additionalView = UIView()
    let countTextField = UITextField()
    var labelText  = ""
    let densityView = UIView()
    let valueLabel = UILabel()
    let densitySlider = UISlider()
    let printSpeedView = UIView()
    let speedTextField = UITextField()
    var print_speedText = ""
    //contract view
    let contrastView = UIView()
    let selectContrastLabel = UILabel()
    let hexColor = "#004368" // Replace with your hex color
    let toolbar = UIToolbar()
       let pickerView = UIPickerView()

   
       var selectedOption: String? = "128"
    var firstTimeChecking = 0
    let BEAN_NAME = "AC695X_1X(BLE)"
    var alertController: UIAlertController!
    var activityIndicator: UIActivityIndicatorView!
  
    override func viewDidLoad() {
        super.viewDidLoad()
        
        manager = CBCentralManager(delegate: self, queue: nil)
        //for all verable
        let systemBackgroundColor = UIColor.systemBackground
        print(systemBackgroundColor)
       // self.bluetoothViewModel.disconnectfrmall()
        
        setupScrollView()
        setupToolbar()
        addImageView()
        
        showImage()
        checkDiffer()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageViewTapped))
              imageView.addGestureRecognizer(tapGesture)
              imageView.isUserInteractionEnabled = true
        addStatusView()
        
        addAdditionalView()
        addDensityView()
        addPrintSpeedView()
        addContrastView()
        addPrintButton()
        savedpreviousData()
        manager = CBCentralManager(delegate: self, queue: nil)
        manager = CBCentralManager(delegate: self, queue: nil)
     
        if isMyPeripheralConected == true {
            disconnectFromPeripheral()
        }
       
        restartScanning()
        
    }
    func restartScanning() {
        // Clear the previous list of discovered peripherals
        discoveredPeripheralIdentifiers.removeAll()
        discoveredPeripherals.removeAll()

        // Start scanning again
        startScanning()
    }
    func startScanning() {
        manager.scanForPeripherals(withServices: nil, options: nil)
    }
    
    func disconnectFromPeripheral() {
        if let peripheral = peripheral {
            manager?.cancelPeripheralConnection(peripheral)
        }
    }
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        
        var msg = ""
        
        switch central.state {
            
        case .poweredOff:
            msg = "Bluetooth is Off"
        case .poweredOn:
            msg = "Bluetooth is On"
            manager.scanForPeripherals(withServices: nil, options: nil)
        case .unsupported:
            msg = "Not Supported"
        default:
            msg = "😔"
            
        }
        
        print("STATE: " + msg)
        
    }
    var firstTime  = 0
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        
        print("Name: \(peripheral.name ?? "")") //print the names of all peripherals connected.
        
        //you are going to use the name here down here ⇩
        discoveredPeripheralIdentifiers.insert(peripheral.identifier)
        discoveredPeripherals.append(peripheral)
        
       /*
        if peripheral.name == "PL-TP874PLUS-DF6A(BLE)1" { //if is it my peripheral, then connect
            
            self.myBluetoothPeripheral = peripheral     //save peripheral
            self.myBluetoothPeripheral.delegate = self
            
            manager.stopScan()                          //stop scanning for peripherals
            manager.connect(myBluetoothPeripheral, options: nil) //connect to my peripheral
            
        }
        */
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        isMyPeripheralConnected = true //when connected change to true
        peripheral.delegate = self
        peripheral.discoverServices(nil)
        print("Connected")
        //is checking
       
        
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        isMyPeripheralConnected = false //and to false when disconnected
        isMyPeripheralConected = false //when connected change to true
        var statusMessage = "Disconnected from device: " + BEAN_NAME.description
       
        let  hh =  "Disconnected \(peripheral.name ?? "Unknown Peripheral")"
        print("dissssssss")
        firstTime = 0
      
        if(manager.isScanning)
        {
            manager.stopScan()
        }
        else{
            discoveredPeripherals.removeAll()
           disconnectFromPeripheral()
            discoveredPeripheralIdentifiers.removeAll()
        startScanning()
            
        }
        if let presentedAlert = self.presentedViewController as? UIAlertController {
                    // An alert controller is currently presented
                    print("Alert controller is presented")
                    presentedAlert.dismiss(animated: true, completion: nil)
                } else {
                    // No alert controller is currently presented
                    print("No alert controller is presented")
                }
    }
    
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        
        if let servicePeripheral = peripheral.services { //get the services of the peripheral
            
            for service in servicePeripheral {
                
                //Then look for the characteristics of the services
                peripheral.discoverCharacteristics(nil, for: service)
                
            }
            
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        
        if let characterArray = service.characteristics {
            
            for cc in characterArray {
                
                if(cc.uuid.uuidString == "49535343-8841-43F4-A8D4-ECBE34729BB3") { //properties: read, write
                                                   //if you have another BLE module, you should print or look for the characteristic you need.
                    
                    myCharacteristic = cc //saved it to send data in another function.
                    print("getttt")
                    print(myCharacteristic)
                    
                    peripheral.readValue(for: cc) //to read the value of the characteristic
                }
                
            }
        }
        
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
       print(characteristic)
        if(isChecked_plus == false)
        {
            if firstTime == 0
            {
                firstTime = 1
                Thread.sleep(forTimeInterval: 5.0)
            }
            else{
                Thread.sleep(forTimeInterval: 3.0)
            }
        }
        else if(isChecked_plus == true)
        {
            if firstTime == 0
            {
                firstTime = 1
                Thread.sleep(forTimeInterval: 5.0)
            }
            else{
                Thread.sleep(forTimeInterval: 2.0)
            }
            print("From, Plus")
        }
    
        //showLoadingAlert()
      
         let newImage = convertImageToDifferentColorScale(with: UIImage(named: "man")!, imageStyle: "CIPhotoEffectNoir")
                                  print(newImage)
                                  print("V")
                              
                                 let operationQueue = OperationQueue()
                          // convertToGrayScaleAndPrint(with: newImage, peripheral: peripheral, characteristic: myCharacteristic)
       
             AllImages(peripheral: peripheral, characteristic: myCharacteristic)
        
        if characteristic.uuid.uuidString == "49535343-8841-43F4-A8D4-ECBE34729BB3" {
            if let readValue = characteristic.value {
                let value = readValue.withUnsafeBytes {
                    $0.load(as: Int.self)
                }
                print(value)
            } else {
                print("Error: Characteristic value is nil")
            }
        }
    }
    
    //if you want to send a string you can use this function.
    func writeValue() {
        
        if isMyPeripheralConnected { //check if myPeripheral is connected to send data
            
            let dataToSend: Data = "Hello World!".data(using: String.Encoding.utf8)!
            
            myBluetoothPeripheral.writeValue(dataToSend, for: myCharacteristic, type: CBCharacteristicWriteType.withoutResponse)    //Writing the data to the peripheral
            
        } else {
            print("Not connected")
        }
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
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
    func convertToGrayScaleAndPrint(with image: UIImage, peripheral: CBPeripheral, characteristic: CBCharacteristic) {
               let newImage = convertImageToDifferentColorScale(with: UIImage(named: "man")!, imageStyle: "CIPhotoEffectNoir")
              
        let _: CGFloat = 0.5
               let compressedImage = compressImage(newImage)
               guard let cpclData = checkingmm1(with: compressedImage) else {
                   print("Error: Unable to convert image to CPCL data.")
                   return
               }

               var  chunkSize = 182 // Specify the chunk size (adjust as needed)
               var offset = 0

               // Create a concurrent dispatch queue for parallel execution
               let dispatchQueue = DispatchQueue(label: "com.tht.CPCLProject", qos: .background, attributes: .concurrent)
               self.showToast(message: "This is a toast message!", seconds: 3.0)
        var angenl_Count = 0
        for _ in 0..<5 {
            chunkSize = 182
            offset = 0
            Thread.sleep(forTimeInterval: 2.0)
           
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
           
           
    func checkingmm1(with image: UIImage) -> Data? {
           let width = 576 ///364Int(image.size.width)
           let height = 816//364Int(image.size.height)

           // Pixels will be drawn in this array
           var pixels = [UInt32](repeating: 0, count: width * height)

           let colorSpace = CGColorSpaceCreateDeviceRGB()

           // Create a context with pixels
           guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else {
               return nil
           }

           // Calculate the centered origin for drawing the image
           let originX = (width - Int(image.size.width)) / 2
           let originY = (height - Int(image.size.height)) / 2

           context.draw(image.cgImage!, in: CGRect(x: originX, y: originY, width: width, height: height))

           var bytes = [UInt8](repeating: 0, count: width / 8 * height)
           var p = [Int](repeating: 0, count: 8)
           var bw = 0

           for y in 0..<height {
               for x in 0..<(width / 8) {
                   for z in 0..<8 {
                       let rgbaPixel = pixels[y * width + x * 8 + z]

                       let red = (rgbaPixel >> 16) & 0xFF
                       let green = (rgbaPixel >> 8) & 0xFF
                       let blue = rgbaPixel & 0xFF
                       let gray = 0.299 * Double(red) + 0.587 * Double(green) + 0.114 * Double(blue) // Grayscale conversion formula

                       if gray <= 128 {
                           p[z] = 1
                       } else {
                           p[z] = 0
                       }
                   }

                   let value = p[0] * 128 + p[1] * 64 + p[2] * 32 + p[3] * 16 + p[4] * 8 + p[5] * 4 + p[6] * 2 + p[7]
                   bytes[bw] = UInt8(value)
                   bw += 1
               }
           }
           print(bytes.count)
           
           var commandData = Data()
              
                      
              



    let t_line1 = "! 0 200 200 \(height) 1 \r\n"
    let t_line2 = "PW \(width)\r\n"
    let t_line3 = "DENSITY 12\r\n"
    let t_line4 = "SPEED 6\r\n"
    let t_line5 = "CG \(width/8) \(height) "
    let t_line6="0 0 "

    let cpclCommands = t_line1 + t_line2 + t_line3 + t_line4 + t_line5 + t_line6


    let imageData = Data(bytes: &bytes, count: bytes.count)

       

   //print(imageData)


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

    
                     
           return cpclData;
           
              }
    //update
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

    deinit {
        // Invalidate the timer when the view controller is deallocated to avoid memory leaks
        timer?.invalidate()
    }

      
}
//saveed data

