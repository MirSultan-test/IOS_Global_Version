//
//  PDFBufferCompleteController.swift
//  Runner
//
//  Created by sang on 30/4/24.
//

import UIKit
import UIKit
import CoreBluetooth
import SPIndicator
import SVProgressHUD
import DataCompression
import Combine
import Network
import AVKit
import AVFoundation

class PDFBufferCompleteController: UIViewController ,  UIScrollViewDelegate ,UITextFieldDelegate, UIPickerViewDataSource, UIPickerViewDelegate,BLEManagerDelegate, CBCentralManagerDelegate {
    //2025-10-02 wifi by angenl========
    var AngenlmPlayer: AVAudioPlayer?
    var client: SimpleTCPClient?
    var alertAngenlController: UIAlertController?
    var Angenlmusiccode = "0"
    var AngenlbackIden: UIBackgroundTaskIdentifier = .invalid
    //========================
    func bleManager(_ bleManager: BLEManager, didDiscoverPeripheral peripheral: CBPeripheral) {
        if !discoveredPeripherals.contains(where: { $0.identifier == peripheral.identifier }) {
            discoveredPeripherals.append(peripheral)
            print("Discovered peripheral: \(peripheral.name ?? "Unknown")")
           
        }
    }
    
    func bleManager(_ bleManager: BLEManager, didConnectToPeripheral peripheral: CBPeripheral) {
        print("Connected to peripheral: \(peripheral.name ?? "Unknown")")
        self.myBluetoothPeripheral = peripheral
        self.isMyPeripheralConnected = true
        self.fromimageprint = false
        //
        self.is_clicked == false
        self.printButton.isEnabled = true
        //
    }
    
    func bleManager(_ bleManager: BLEManager, didReceiveData data: Data) {
        var  hexString = data.map { String(format: "%02x", $0) }.joined()
                  print("Buffer String :", hexString)
        if hexString.isEmpty {
            if fromimageprint == false
            {
                let ble_name = printerLabel.text!
                if let range = ble_name.range(of: "PRO", options: .backwards) {
                    print("String contains 'PRO' at index: \(range.lowerBound)")
                } else {
                    //
                    if (self.commandFromAPI.lowercased() == "cpcl"){
                       
                        self.convertAndprintToCPClPrinter(cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                    }
                    else{
                        self.convertAndprintToCPClPrinter(cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                       /*
                        let imageWidth: CGFloat = 320.0
                        let imageHeight: CGFloat = 240.0
                        var checking: Int? = 0
                        for currentIndex in 0..<self.allpdfimages.count {
                            if self.allpdfimages.indices.contains(currentIndex) {
                                let originalImage = self.convertDataToRotatedImage( self.allpdfimages[currentIndex])
                                let newSize = CGSize(width: imageWidth, height: imageHeight)
                                UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                                UIColor.white.setFill()
                                UIRectFill(CGRect(origin: .zero, size: newSize))
                                originalImage?.draw(in: CGRect(origin: .zero, size: newSize))
                                if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                    UIGraphicsEndImageContext()
                                    if ( self.isChecked == true)
                                    {
                                        self.covertToGrayScalezAngenl2(with: self.convertGreyImgByFloyd(newImage) ?? newImage, cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                                       
                                    }
                                    else{
                                      
                                        self.covertToGrayScalezAngenl2(with: newImage, cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                                    }
                                }
                            }
                        }
                        */
                    }
                    //
                    
                }
            }
        } else {
            //
            var adjustedHexValues = ""
                        let hexSubstrings = stride(from: 0, to: hexString.count, by: 2).map {
                            String(hexString[hexString.index(hexString.startIndex, offsetBy: $0)..<hexString.index(hexString.startIndex, offsetBy: $0+2)])
                        }
                        for hexSubstring in hexSubstrings {
                        if let decimalValue = UInt8(hexSubstring, radix: 10) {
                              if decimalValue >= 30
                            {
                                  let adjustedValue =  decimalValue - 30
                                  adjustedHexValues += String(adjustedValue)
                              }
                                
                            } else {
                                print("Error: Unable to convert hex substring to decimal")
                                adjustedHexValues =  "0"
                                return
                            }
                        }
            if let bufferValue  = Int(adjustedHexValues){
                
                self.buffer_amoount = bufferValue
                if fromimageprint == true
                {
                    if  self.buffer_amoount >= count_read_data{
                        
                            if compressedDataArrayforPrint.count > 0 && self.currentIndex_sending <= compressedDataArrayforPrint.count {
                                print("Can write index : \(self.currentIndex_sending) And Data  \(count_read_data) on buffer \(self.buffer_amoount)")
                                let data = compressedDataArrayforPrint[self.currentIndex_sending]
                                bleManager.write(data: data)
                            }
                            else {
                                print("KIKIKI")
                            }
                        
                        
                    }
                    else {
                        bleManager.readData()
                    }
                    
                }
                else {
                   // self.convertAndprintToCPClPrinter(cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                    
                    print(self.commandFromAPI)
                     if (self.commandFromAPI.lowercased() == "cpcl"){
                        
                         self.convertAndprintToCPClPrinter(cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                     }
                     else{
                         self.convertAndprintToCPClPrinter(cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                        /*
                         let imageWidth: CGFloat = 320.0
                         let imageHeight: CGFloat = 240.0
                         var checking: Int? = 0
                         for currentIndex in 0..<self.allpdfimages.count {
                             if self.allpdfimages.indices.contains(currentIndex) {
                                 let originalImage = self.convertDataToRotatedImage( self.allpdfimages[currentIndex])
                                 let newSize = CGSize(width: imageWidth, height: imageHeight)
                                 UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                                 UIColor.white.setFill()
                                 UIRectFill(CGRect(origin: .zero, size: newSize))
                                 originalImage?.draw(in: CGRect(origin: .zero, size: newSize))
                                 if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                     UIGraphicsEndImageContext()
                                     if ( self.isChecked == true)
                                     {
                                         self.covertToGrayScalezAngenl2(with: self.convertGreyImgByFloyd(newImage) ?? newImage, cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                                        
                                     }
                                     else{
                                       
                                         self.covertToGrayScalezAngenl2(with: newImage, cph: self.myBluetoothPeripheral, charch: self.writeCharacteristic)
                                     }
                                 }
                             }
                         }
                         */
                     }
                    
                }
                print("new  Buffer  Value : ", self.buffer_amoount)
                
            }
            //
        }
        
       
    }
    func dismissloading(){
        DispatchQueue.main.async {
            if let presentedViewController = self.presentedViewController {
                if presentedViewController.isKind(of: UIAlertController.self) {
                  
                    presentedViewController.dismiss(animated: true, completion: nil)
                }
            }
        }
    }
    private var  tracking_number = 0
     var printCounts: [Int: Int] = [:]
    func bleManager(_ bleManager: BLEManager, didWriteData data: Data, error: Error?) {
        if let error = error {
            print("Error writing data: \(error.localizedDescription)")
        } else {
            print("Data written successfully: \(data) inex \(self.currentIndex_sending)")
            if self.isChecked_plus == true
            {
                //if plus is clicked
                if self.currentIndex_sending >= self.compressedDataArrayforPrint.count - 1
                {
                    printCounts[self.tracking_number, default: 0] += 1
                    //check last index
                    if let stringValue = countTextField.text, let intValue = Int(stringValue) {
                        //convert string to int
                        if let count = printCounts[tracking_number], count >= intValue {
                            //check copy is equal or not
                            self.tracking_number = self.tracking_number + 1
                            if self.tracking_number == allpdfimages.count
                            {
                               
                                self.currentIndex_sending = compressedDataArrayforPrint.count + 1
                                self.trackingPrintingNumber(message: self.languageFile.getcurrentprinting(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!), totalamountprint: self.allpdfimages.count, currentprinting: tracking_number)
                                self.dismissloading()
                                self.tracking_number = 0
                                print(self.How_muchhh)
                            }
                            else {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                    self.trackingPrintingNumber(message: self.languageFile.getcurrentprinting(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!), totalamountprint: self.allpdfimages.count, currentprinting: self.tracking_number)
                                    
                                    self.processImageAtIndex(self.tracking_number, peripheral: self.myBluetoothPeripheral, characteristic: self.writeCharacteristic)
                                }
                            }
                           
                            
                            //check copy is equal or not
                            
                        }
                        else {
                            print("ggggggggg")
                           
                            //
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                self.trackingPrintingNumber(message: self.languageFile.getcurrentprinting(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!), totalamountprint: self.allpdfimages.count, currentprinting: self.tracking_number)
                                
                                self.processImageAtIndex(self.tracking_number, peripheral: self.myBluetoothPeripheral, characteristic: self.writeCharacteristic)
                            }
                            //
                            

                        }

                        //convert string to int
                    }
                    //check last index
                    
                    
                }
                else {
                    //send data
                    let ble_name = printerLabel.text!

                    // Check if the string contains "PRO"
                    if let range = ble_name.range(of: "PRO", options: .backwards) {
                        self.currentIndex_sending = self.currentIndex_sending + 1
                        self.sendDataRecursively(index: self.currentIndex_sending)
                    } else {
                        self.currentIndex_sending = self.currentIndex_sending + 1
                        self.sendDataRecursivelyPlus(index: self.currentIndex_sending)
                    }
                    //send data
                }
                //if plus is clicked
            }
            // if plus not clicked
            else {
                //check in cpcl
                if (self.commandFromAPI.lowercased() == "cpcl"){
                    //cpcl
                    printCounts[self.tracking_number, default: 0] += 1
                    //check last index
                    if let stringValue = countTextField.text, let intValue = Int(stringValue) {
                        //convert string to int
                        if let count = printCounts[tracking_number], count >= intValue {
                            //
                            self.tracking_number = self.tracking_number + 1
                            if self.tracking_number == allpdfimages.count
                            {
                               
                                self.currentIndex_sending = compressedDataArrayforPrint.count + 1
                                self.trackingPrintingNumber(message: self.languageFile.getcurrentprinting(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!), totalamountprint: self.allpdfimages.count, currentprinting: tracking_number)
                                self.dismissloading()
                                self.tracking_number = 0
                                print(self.How_muchhh)
                            }
                            else {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                    self.trackingPrintingNumber(message: self.languageFile.getcurrentprinting(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!), totalamountprint: self.allpdfimages.count, currentprinting: self.tracking_number)
                                    
                                    self.processImageAtIndex(self.tracking_number, peripheral: self.myBluetoothPeripheral, characteristic: self.writeCharacteristic)
                                }
                            }
                            //
                            
                        }
                        else {
                            print("ggggggggg")
                           
                            //
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                                self.trackingPrintingNumber(message: self.languageFile.getcurrentprinting(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!), totalamountprint: self.allpdfimages.count, currentprinting: self.tracking_number)
                                
                                self.processImageAtIndex(self.tracking_number, peripheral: self.myBluetoothPeripheral, characteristic: self.writeCharacteristic)
                            }
                            //
                        }
                        
                    }
                    //cpcl
                    
                }
                else {
                    self.currentIndex_sending = compressedDataArrayforPrint.count + 1
                   
                    self.dismissloading()
                    self.tracking_number = 0
                }
                //check in cpcl
                
            }
          
        }
    }
    func processImageAtIndex(_ index: Int, peripheral: CBPeripheral, characteristic: CBCharacteristic) {
        guard index >= 0 && index < allpdfimages.count else {
            print("Invalid index: \(index)")
            return
        }
        self.currentIndex_sending = 0
        self.compressedDataArrayforPrint.removeAll()
        
        let imageData = allpdfimages[index]
        guard let image = UIImage(data: imageData) else {
            print("Failed to create UIImage from data at index: \(index)")
            return
        }
        let originalImage = self.convertDataToRotatedImage(imageData)
        let imageWidth: CGFloat = CGFloat(Int(originalImage!.cgImage!.width))
        let imageHeight: CGFloat = CGFloat(Int(originalImage!.cgImage!.height))
        let newSize = CGSize(width: imageWidth, height: imageHeight)
        ImageCache.shared.clearMemoryCache()
        cleanfullmemory()
        autoreleasepool {
            UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
            UIColor.white.setFill()
            UIRectFill(CGRect(origin: .zero, size: newSize))
            originalImage?.draw(in: CGRect(origin: .zero, size: newSize))
            if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                UIGraphicsEndImageContext()
                if self.isChecked == true {
                    if isChecked_plus == false {
                        Thread.sleep(forTimeInterval: 2.0)
                    }
                    self.singleImagePrintinCPCLPrinterPlusAndNonPlus(with: self.convertGreyImgByFloyd222(newImage)!, peripheral: peripheral, characteristic: characteristic)
                    if isChecked_plus == false {
                        Thread.sleep(forTimeInterval: 2.0)
                    }
                } else {
                    if isChecked_plus == false {
                        Thread.sleep(forTimeInterval: 2.0)
                    }
                    self.singleImagePrintinCPCLPrinterPlusAndNonPlus(with: newImage,  peripheral: peripheral, characteristic: characteristic)
                    if isChecked_plus == false {
                        Thread.sleep(forTimeInterval: 2.0)
                    }
                }
            } else {
                print("Error: Unable to get image from context at index \(index)")
            }
        }
    }
    func bleManager(_ bleManager: BLEManager, didDiscoverCharacteristics readCharacteristic: CBCharacteristic?, writeCharacteristic: CBCharacteristic?) {
        if let readCharacteristic = readCharacteristic {
            print("Read Characteristic: \(readCharacteristic.uuid)")
            self.readCharacteristic = readCharacteristic;
        }

        if let writeCharacteristic = writeCharacteristic {
            self.writeCharacteristic = writeCharacteristic;
            print("Write Characteristic: \(writeCharacteristic.uuid)")
           
        }
        
    }
    public var count_read_data = 0
    public var fromimageprint  = false
    let scrollView: UIScrollView = {
            let scrollView = UIScrollView()
            scrollView.translatesAutoresizingMaskIntoConstraints = false
            return scrollView
        }()
    var allpdfimages: [Data] = []
    var processedIndices = Set<Int>()
  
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
    private  var isMyPeripheralConected = false
    private var centralManager: CBCentralManager!
     var discoveredPeripherals: [CBPeripheral] = []
   
    private var peripheral:CBPeripheral!
    //data get
    private var imageData: Data?
     var rotationDegree: Int?
     var imageWidth: Int?
     var imageHeight: Int?
    private var printterType: String?
    public  var printercategory: String?
    private  var howmanycopies: Int?
    private var howmuchprintspeed: Int?
    private var howmuchdensity: Int?
    private var constract_value_get: Double?
     var languageCode:String?
    var currentIndex_sending = 0
     var currentIndex = 0
     var timer: Timer?
    //new
    let service333 = "49535343-FE7D-4AE5-8FA9-9FAFD205E455".uppercased()
    let  char  = "49535343-8841-43F4-A8D4-ECBE34729BB3"
    var myBluetoothPeripheral : CBPeripheral!
    var writeCharacteristic : CBCharacteristic!
    var readCharacteristic : CBCharacteristic!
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

   
      var selectedOption: String? = "180"
    let BEAN_NAME = "AC695X_1X(BLE)"
     var alertController: UIAlertController!
    private  var activityIndicator: UIActivityIndicatorView!
    //from API
     var commandFromAPI = "esc"
     var widthFromAPI : Int = 0
      var heightFromAPI : Int = 0
     var buffer_amoount = 0
    var goto_print_cpcl = 0
      var compressedDataArrayforPrint: [Data] = []
    var bleManager: BLEManager?
    //2025-10-02 ble by angenl========
   // var angenlbleManagerWithR: AngenlBLEManager?
    var angenlbleManager: AngenlBLEManagerWithRT?
    //========================
    let printButton = UIButton(type: .system)
    var is_clicked = false;
    var getThermalBlueToothName="1"
    let manager = StoredInLocalDatabaseListManager()
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let newData = StoredInLocalDatabaseModel(
            BLE_name: "PrinterB",
            maxHeight: 3000,
            maxWidth: 2000,
            command: "TestCommand",
            sliderImageMark: "Marked"
        )
        //let getThermeBluetoothName = "PL-TP870SPRO-1E4B(BLE)"
        
        //2025-07-26 by angenl========================
        //self.commandFromAPI = "zip"
        saveTextToUserDefaults(text: self.getThermalBlueToothName, key: "myTextKey")
//=============================================
        //self.printerLabel.text="PL-TP870SPRO-1E4B"
        //2025-09-04 by angenl=====================
        selectedOption = selectContrastLabel.text
        //====================================
        manager.addData(newData)

        // Retrieve and print the updated data list
        let updatedList = manager.getPreviousDataList()
        for data in updatedList {
            print("KKKKKKKK")
            print(data.toDictionary())
        }
        let foundItem = manager.searchByBLEName("PrinterB")
        print("SEEEESSSS")
        print(foundItem.toDictionary())
        //2025-10-02 by angenl ble 之前的价格判断============
        if self.commandFromAPI.lowercased() != "zip"
        {
            self.centralManager = CBCentralManager(delegate: self, queue: nil)
            bleManager = BLEManager()
                   bleManager?.delegate = self
        }

     //====================
        take_permission()
        setupScrollView()
        setupToolbar()
        addImageView()
        showImage()
        if self.commandFromAPI.lowercased() == "cpcl"
        {
            checkDiffer()
        }
        else
        {
            checkDiffer()
        }
    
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
        //2025-09-04 by angenl=====================
        selectedOption = selectContrastLabel.text
        //====================================
       cleanfullmemory()
        print("Image Width : \(self.imageWidth)")
        

    }
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
           
            bleManager?.startScanning()
        } else {
            // Handle other states
        }
    }
    
    func savedpreviousData(){
        if let retrievedDensityValue = retrieveTextFromUserDefaults(key: "Density") {
            valueLabel.text = retrievedDensityValue
           if  let density_previousInt = Float(retrievedDensityValue)
            {
               densitySlider.value = density_previousInt
            }
        }
        if let retrievedPrinterSpeedValue = retrieveTextFromUserDefaults(key: "printer_speed") {
            speedTextField.text = retrievedPrinterSpeedValue
        }
        if let retrievedPrinterConstractValue = retrieveTextFromUserDefaults(key: "constract") {
            selectContrastLabel.text = retrievedPrinterConstractValue
            
        }
        if let retrivedplusvalue = retrieveTextFromUserDefaults(key: "plus") {
            if (retrivedplusvalue == "1" && self.commandFromAPI.lowercased() == "cpcl")
            {
                isChecked_plus = true
                plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
            }
            else{
                isChecked_plus = false
                plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
            }
        }
        if let retriveddeffvalue = retrieveTextFromUserDefaults(key: "deff") {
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
            previousStatus = "\(languageFile.getConnetced(forLanguage: languageCode!))"
        } else {
        
            let printcopyhex = "#FF0000"
            let buttonColorhex = UIColor(hex: printcopyhex)
            if previousStatus != "\(languageFile.getNotConnected(forLanguage: languageCode!))" {
                connectionStatusLabel.text = "\(languageFile.getNotConnected(forLanguage: languageCode!))"
                connectionStatusLabel.textColor = buttonColorhex
                let attributedString = NSMutableAttributedString()
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "bluetooth_2")?.withRenderingMode(.alwaysTemplate)
                imageAttachment.bounds = CGRect(x: 0, y: -4, width: 25, height: 30)
                let imagePart = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imagePart)
                let baselineOffset: CGFloat = 2.0
                let textPart = NSAttributedString(string: "\(languageFile.getNotConnected(forLanguage: languageCode!))", attributes: [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 18), NSAttributedString.Key.foregroundColor: buttonColorhex, NSAttributedString.Key.baselineOffset: baselineOffset])
                attributedString.append(textPart)
                connectionStatusLabel.attributedText = attributedString
                connectionStatusLabel.tintColor = buttonColorhex
                previousStatus = "\(languageFile.getNotConnected(forLanguage: languageCode!))"
            }

        }
    }

    deinit {
        timer?.invalidate()
    }
    func convertAndprintToCPClPrinter(cph: CBPeripheral, charch: CBCharacteristic) {
        if self.allpdfimages.count == 1 {
            
           /*
            var indexToPrint = 2
            let imageData = self.allpdfimages[0]
            if let image = UIImage(data: imageData) {
                let imageWidth: CGFloat = CGFloat(Int(image.cgImage!.width))
                var imageHeight: CGFloat = CGFloat(Int(image.cgImage!.height))
                 if imageHeight > 1080
                {
                     imageHeight =  1080
                 }
                print("uuuuuuuuu \(imageWidth)")
                print("uuuuuuuu \(imageHeight)")
                let originalImage = self.convertDataToRotatedImage(imageData)
                
                let newSize = CGSize(width: imageWidth, height: imageHeight)
             
                ImageCache.shared.clearMemoryCache()
                cleanfullmemory()
                autoreleasepool {
                    UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                    UIColor.white.setFill()
                    UIRectFill(CGRect(origin: .zero, size: newSize))
                    originalImage?.draw(in: CGRect(origin: .zero, size: newSize))
                    print("ffff \(originalImage?.cgImage?.width)")
                    if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                      
                        UIGraphicsEndImageContext()
                        if self.isChecked == true {
                            if(isChecked_plus == false) {
                                Thread.sleep(forTimeInterval: 2.0)
                            } else {
                            }
                          self.singleImagePrintinCPCLPrinterPlusAndNonPlus(with: self.convertGreyImgByFloyd222(newImage)!, peripheral: cph, characteristic: charch)
                            if(isChecked_plus == false) {
                                Thread.sleep(forTimeInterval: 2.0)
                            } else {
                            }
                        } else {
                            if(isChecked_plus == false) {
                                Thread.sleep(forTimeInterval: 2.0)
                            } else {
                            }
                            var imageee = self.convertGreyImgByFloyd222(newImage)
                            if (self.commandFromAPI.lowercased() == "cpcl"){
                                print("ggggggg \(newImage.cgImage?.width)")
                                
                                //self.singleImagePrintinCPCLPrinterPlusAndNonPlus(with: newImage, peripheral: cph, characteristic: charch)
                            }
                            else {
                                //self.singleImagePrintinCPCLPrinterPlusAndNonPlus(with: newImage, peripheral: cph, characteristic: charch)
                            }
                           
                           
                            if(isChecked_plus == false) {
                                Thread.sleep(forTimeInterval: 2.0)
                            } else {
                            }
                        }
                    } else {
                    }
                }
            }
            
            */
            self.processbyindex(with: self.allpdfimages, peripheral: cph, characteristic: charch ,index_current : 0) { [weak self] in
                
            }
        }
        
        else {
            self.processbyindex(with: self.allpdfimages, peripheral: cph, characteristic: charch ,index_current : 0) { [weak self] in
                
            }
        }
        
    }
    typealias PagePrintCompletionHandler = () -> Void
    func processbyindex(with images: [Data], peripheral: CBPeripheral, characteristic: CBCharacteristic,index_current : Int, completionHandler: PagePrintCompletionHandler? = nil) {
      
        let imagecount = self.allpdfimages.count
        let processingQueue = DispatchQueue(label: "imageProcessingQueue")
        var currentIndex = index_current
        func processNextImage() {
            processingQueue.async {
                guard currentIndex < imagecount else {
                    // All images processed
                    return
                }
                let imageData = self.allpdfimages[currentIndex]
                if let image = UIImage(data: imageData), let originalImage = self.convertDataToRotatedImage(imageData) {
                    let imageWidth: CGFloat = CGFloat(Int(image.cgImage!.width))
                    var imageHeight: CGFloat = CGFloat(Int(image.cgImage!.height))
                     if imageHeight > 1080
                    {
                         imageHeight =  1080
                     }
                    print("Printing image at index: \(currentIndex)")
                    var tracking_print =  currentIndex + 1
                    self.trackingPrintingNumber(message: self.languageFile.getcurrentprinting(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!), totalamountprint: self.allpdfimages.count, currentprinting: tracking_print)
                    let newSize = CGSize(width: imageWidth, height: imageHeight)
                    ImageCache.shared.clearMemoryCache()
                    self.cleanfullmemory()
                    autoreleasepool {
                        UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                        UIColor.white.setFill()
                        UIRectFill(CGRect(origin: .zero, size: newSize))
                        originalImage.draw(in: CGRect(origin: .zero, size: newSize))
                        if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                            UIGraphicsEndImageContext()
                            if self.isChecked {
                                self.singleImagePrintinCPCLPrinterPlusAndNonPlus(with: self.convertGreyImgByFloyd222(newImage)!, peripheral: peripheral, characteristic: characteristic)
                            } else {
                                if let grayImage = self.convertGreyImgByFloyd222(newImage) {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                        self.singleImagePrintinCPCLPrinterPlusAndNonPlus(with: grayImage, peripheral: peripheral, characteristic: characteristic)
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                        }
                                    }
                                }
                            }
                        } else {
                            print("Errrrrrrrrr \(currentIndex)")
                        }
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.001) {
                    
                    print("Come in second place ")
                    if currentIndex >= self.allpdfimages.count {
                        self.startPrintingNotification111(message: self.languageFile.getSuccessFullyPrint(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!))
                       
                        self.dismissloading()
                    }
                }
            }
        }

        processNextImage() // Start processing images
    }
    func singleImagePrintinCPCLPrinterPlusAndNonPlus(with image: UIImage, peripheral: CBPeripheral, characteristic: CBCharacteristic) {
        guard let cpclData = covertToGrayScalezAngen_cpcl(with: image,imageheight2: image.cgImage!.height,imagewidth2: image.cgImage!.width) else {
            return
        }
        let completionHandler: () -> Void = {
        }
        if isChecked_plus == true {
            self.goto_print_cpcl = 22
            var ble_name = printerLabel.text!
            
            withplusoperationcomplile(cpclData: cpclData, peripheral: peripheral, characteristic: characteristic,completionHandler: completionHandler)

        } else {
            print("WithoutPlusss")
            if (self.commandFromAPI.lowercased() == "cpcl"){
                self.bleManager?.writeWithoutPlus(data: cpclData )
            }
            else {
                //
                let imageWidth: CGFloat = 320.0
                            let imageHeight: CGFloat = 240.0
                            var checking: Int? = 0
                            for currentIndex in 0..<allpdfimages.count {
                                if allpdfimages.indices.contains(currentIndex) {
                                    let originalImage = convertDataToRotatedImage( allpdfimages[currentIndex])
                                    let newSize = CGSize(width: imageWidth, height: imageHeight)
                                    UIGraphicsBeginImageContextWithOptions(newSize, true, 0.0)
                                    UIColor.white.setFill()
                                    UIRectFill(CGRect(origin: .zero, size: newSize))
                                    originalImage?.draw(in: CGRect(origin: .zero, size: newSize))

                                    if let newImage = UIGraphicsGetImageFromCurrentImageContext() {
                                        UIGraphicsEndImageContext()
                                        if ( isChecked == true)
                                        {
                                            covertToGrayScalezAngenl2(with: convertGreyImgByFloyd(newImage) ?? newImage, cph: peripheral, charch: self.writeCharacteristic)
                                           
                                        }
                                        else{
                                          
                                            covertToGrayScalezAngenl2(with: newImage, cph: peripheral, charch: self.writeCharacteristic)
                                        }

                                          //  covertToGrayScalezAngenl2(with: newImage, cph: peripheral, charch: characteristic)
                                        
                                    }
                                }
                            }
                //
            }
            
        }
    }
    func withoutplusoperation22(cpclData: Data, peripheral: CBPeripheral, characteristic: CBCharacteristic)
    {
        var get_count = 0;
        dismissloading()
        var copy_String22 = countTextField.text
        var count_split = 0
        if var  mmm22  = Int(copy_String22!){
            for _ in 0..<mmm22
            {
                Thread.sleep(forTimeInterval: 2.0)
               var  chunkSize = 179
                var offset = 0
            var    angenl_Count = 0
                while offset < cpclData.count {
                    let chunkLength = min(cpclData.count - offset, chunkSize)
                    let chunkData = cpclData.subdata(in: offset..<offset + chunkLength)
                        //peripheral.writeValue(chunkData, for: characteristic, type: .withoutResponse)
                    self.bleManager?.write(data: chunkData )
                    offset += chunkLength
                    angenl_Count = angenl_Count + 1
                    if (angenl_Count > 50 && angenl_Count <= 100)
                    {
                        Thread.sleep(forTimeInterval: 0.025)
                    }
                    else if (angenl_Count > 100 && angenl_Count <= 150)
                    {
                        Thread.sleep(forTimeInterval: 0.027)
                    }
                    
                    else if (angenl_Count > 150 && angenl_Count <= 200)
                    {
                        Thread.sleep(forTimeInterval: 0.030)
                    }
                    else if (angenl_Count > 200 && angenl_Count <= 250)
                    {
                        Thread.sleep(forTimeInterval: 0.033)
                    }
                     
                    else if (angenl_Count > 250 && angenl_Count <= 300)
                    {
                        Thread.sleep(forTimeInterval: 0.035)
                    }
                     
                    else if (angenl_Count > 300 && angenl_Count <= 350)
                    {
                        Thread.sleep(forTimeInterval: 0.037)
                    }
                    else if (angenl_Count > 350 && angenl_Count <= 400)
                    {
                        Thread.sleep(forTimeInterval: 0.040)
                    }
                    else if (angenl_Count > 400 && angenl_Count <= 450)
                    {
                        Thread.sleep(forTimeInterval: 0.043)
                    }
                    else if (angenl_Count > 450 && angenl_Count <= 500)
                    {
                        Thread.sleep(forTimeInterval: 0.045)
                    }
                    else if (angenl_Count > 500 && angenl_Count <= 550)
                    {
                        Thread.sleep(forTimeInterval: 0.047)
                    }
                    else if (angenl_Count > 550 && angenl_Count <= 600)
                    {
                        Thread.sleep(forTimeInterval: 0.050)
                    }
                    else if (angenl_Count > 600)
                    {
                        Thread.sleep(forTimeInterval: 0.050)
                    }
                    else
                    {
                        Thread.sleep(forTimeInterval: 0.020)
                    }
                }
                Thread.sleep(forTimeInterval: 4.0)
            }
        }
    }
    func covertToGrayScalezAngen_cpcl(with image: UIImage, imageheight2 : Int?, imagewidth2: Int?) -> Data? {
        let width = Int(image.size.width)
        let height = Int(image.size.height)
        print("KKK \(width) \(imageWidth)")
        print("KKK \(height)  \(imageWidth)")
    var pixels = [UInt32](repeating: 0, count: width * height)
let colorSpace = CGColorSpaceCreateDeviceRGB()
               guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else {
                   return nil
               }
        context.setFillColor(UIColor.white.cgColor)
        context.fill(CGRect(origin: .zero, size: CGSize(width: width, height: height)))
            let originX = (width - Int(image.size.width)) / 2
            let originY = (height - Int(image.size.height)) / 2
        context.draw(image.cgImage!, in: CGRect(x: originX, y: originY, width: Int(image.size.width), height: Int(image.size.height)))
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
                     
                     if var color_detec = Double(selectedOption!)
                     {
                         
                         if gray > color_detec {
                             p[z] = 0
                          
                         } else {
                             p[z] = 1
                          
                         }
                     }
                     else{
                       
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
        var compressedPrintDataArray: [UInt8] = [UInt8](cpclData)
        return cpclData
        
           }
    func convertGreyImgByFloyd222(_ img: UIImage) -> UIImage? {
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
        let desiredWidth = img.size.width
        let desiredHeight = img.size.height
        guard let resultContext = CGContext(data: nil,
                                            width: Int(desiredWidth),
                                            height: Int(desiredHeight),
                                            bitsPerComponent: 8,
                                            bytesPerRow: 0,
                                            space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
            return nil
        }
        resultContext.draw(cgResult, in: CGRect(x: 0, y: 0, width: desiredWidth, height: desiredHeight))
        guard let result = resultContext.makeImage() else {
            return nil
        }
        let resultImage = UIImage(cgImage: result)
        return resultImage
    }
    func withplusoperationcomplile(cpclData: Data, peripheral: CBPeripheral, characteristic: CBCharacteristic, completionHandler: @escaping () -> Void) {
        if isChecked_plus == true
        {
            //
            var get_count = 0
            var previousBufferSize: Int?
            var sameBufferCountSoFar = 0
            let maxSameBufferCount = 5
            for _ in 0..<1 {
                var count_split = 0
                let spiltdataSize = 1024 * 5
                let totalSplit = (cpclData.count + spiltdataSize - 1) / spiltdataSize
                var spiltParts: [Data] = []
                for i in 0..<totalSplit {
                    let startIndex = i * spiltdataSize
                    let endIndex = min((i + 1) * spiltdataSize, cpclData.count)
                    let chunk = cpclData.subdata(in: startIndex..<endIndex)
                    spiltParts.append(chunk)
                }
                for j in 0..<totalSplit {
                    let raw = spiltParts[j]
                    let gzipped = raw.zip()
                    
                    if  gzipped!.count > 2000
                    {
                        print("Data Ziped \(gzipped!.count)")
                        let totalLength_raw = raw.count
                        let spiltdataSize_raw = 256 * 5
                        let totalSplit_raw = (totalLength_raw + spiltdataSize_raw - 1) / spiltdataSize_raw
                        print("KKKK\(totalSplit_raw)")
                        //
                        var spiltParts11: [Data] = []
                        for i in 0..<totalSplit_raw {
                            let startIndex = i * spiltdataSize_raw
                            let endIndex = min((i + 1) * spiltdataSize_raw, raw.count)
                            let chunk = raw.subdata(in: startIndex..<endIndex)
                            spiltParts11.append(chunk)
                        }
                        //
                        for j in 0..<totalSplit_raw {
                            let raw = spiltParts11[j]
                            let gzipped = raw.zip()
                            
                            //
                            print("Data11 Ziped \(gzipped!.count)")
                            //
                            var compressedDataArray: [UInt8] = []
                            var uint8Array = [UInt8](gzipped!)
                            let newValues: [UInt8] = [120, 156]
                            if uint8Array.count >= 2 {
                                uint8Array[0] = newValues[0]
                                uint8Array[1] = newValues[1]
                            }
                            let outputStreamSizeInBytesx = gzipped!.count
                            let highByte = (outputStreamSizeInBytesx >> 8) & 0xFF
                            let lowByte = outputStreamSizeInBytesx & 0xFF
                            compressedDataArray.append(contentsOf: [0x41, 0x4E])
                            compressedDataArray.append(contentsOf: [0x47, 0x45, 0x4E, 0x4C])
                            compressedDataArray.append(UInt8(highByte))
                            compressedDataArray.append(UInt8(lowByte))
                            let dataFromUInt8Array = Data(uint8Array)
                            var fulldataDataArray = [UInt8](repeating: 0, count: dataFromUInt8Array.count)
                            dataFromUInt8Array.copyBytes(to: &fulldataDataArray, count: dataFromUInt8Array.count)
                            compressedDataArray.append(contentsOf: fulldataDataArray)
                            var lastData = j + 1
                            if lastData == totalSplit {
                                compressedDataArray.append(contentsOf: [0x41])
                            }
                            let compressedPrintData = Data(compressedDataArray)
                            
                            self.compressedDataArrayforPrint.append(compressedPrintData)
                            //
                            
                        }
                        
                        //
                        
                        
                    }
                    else {
                        print("Data Ziped \(gzipped!.count + 2 )")
                        
                        //
                        var compressedDataArray: [UInt8] = []
                        var uint8Array = [UInt8](gzipped!)
                        let newValues: [UInt8] = [120, 156]
                        if uint8Array.count >= 2 {
                            uint8Array[0] = newValues[0]
                            uint8Array[1] = newValues[1]
                        }
                        let outputStreamSizeInBytesx = gzipped!.count
                        let highByte = (outputStreamSizeInBytesx >> 8) & 0xFF
                        let lowByte = outputStreamSizeInBytesx & 0xFF
                        compressedDataArray.append(contentsOf: [0x41, 0x4E])
                        compressedDataArray.append(contentsOf: [0x47, 0x45, 0x4E, 0x4C])
                        compressedDataArray.append(UInt8(highByte))
                        compressedDataArray.append(UInt8(lowByte))
                        let dataFromUInt8Array = Data(uint8Array)
                        var fulldataDataArray = [UInt8](repeating: 0, count: dataFromUInt8Array.count)
                        dataFromUInt8Array.copyBytes(to: &fulldataDataArray, count: dataFromUInt8Array.count)
                        compressedDataArray.append(contentsOf: fulldataDataArray)
                        var lastData = j + 1
                        if lastData == totalSplit {
                            compressedDataArray.append(contentsOf: [0x41])
                        }
                        let compressedPrintData = Data(compressedDataArray)
                        
                        self.compressedDataArrayforPrint.append(compressedPrintData)
                        //
                    }
                    
                }
            }
            let ble_name = printerLabel.text!
            if let range = ble_name.range(of: "PRO", options: .backwards) {
                completionHandler()
                print(compressedDataArrayforPrint)
                self.fromimageprint = true
                processedIndices.removeAll()
                self.currentIndex_sending = 0
                self.count_read_data = 0
                self.new_buffer = 0
                sendDataRecursively(index: 0)
            } else {
                print("KKKKKKKKKKKKKKKKKKKKK")
                completionHandler()
                print(compressedDataArrayforPrint)
                self.fromimageprint = true
                processedIndices.removeAll()
                self.currentIndex_sending = 0
                self.count_read_data = 0
                self.new_buffer = 0
                sendDataRecursivelyPlus(index: 0)
            }
            //
        }
        else {
            //
            print("KKKKAKKAKA")
            
            //
        }
        
       
    }
    func sendDataRecursivelyPlus(index: Int) {
        if self.currentIndex_sending > self.compressedDataArrayforPrint.count
        {
        }
        else
        {
            guard currentIndex_sending < compressedDataArrayforPrint.count else {
                return
            }
            let data = compressedDataArrayforPrint[currentIndex_sending]
            print("KKKKKKKKKKK : \(data)")
           
            self.bleManager?.write(data: data )
         
        }
      
    }
    var How_muchhh = 0;
    var new_buffer = 0
    func sendDataRecursively(index: Int) {
        if self.currentIndex_sending > self.compressedDataArrayforPrint.count
        {
        }
        else
        {
            guard currentIndex_sending < compressedDataArrayforPrint.count else {
                return
            }
            let data = compressedDataArrayforPrint[currentIndex_sending]
            print("HHHHHH : \(data)")
            count_read_data = data.count + 100
            new_buffer = new_buffer + data.count
            How_muchhh = How_muchhh + data.count
            self.bleManager?.readData()
         
        }
      
    }
    func covertToGrayScalezAngenl2(with image: UIImage,  cph : CBPeripheral, charch : CBCharacteristic) -> Data? {
        let width = imageWidth!
        let height = imageHeight!
               var pixels = [UInt32](repeating: 0, count: width * height)
               let colorSpace = CGColorSpaceCreateDeviceRGB()
               guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else {
                   return nil
               }
        context.setFillColor(UIColor.white.cgColor)
        context.fill(CGRect(origin: .zero, size: CGSize(width: width, height: height)))
            let originX = (width - imageWidth!) / 2
            let originY = (height - imageHeight!) / 2
        context.draw(image.cgImage!, in: CGRect(x: originX, y: originY, width: imageWidth!, height: imageHeight!))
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
                     if var color_detec = Double(selectedOption!)
                     {
                         if gray > color_detec{
                             p[z] = 0
                           
                         } else {
                             p[z] = 1
                            
                         }
                     }
                     else{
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
        commandData.append(0x4D)
        commandData.append(0x53)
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
        }
        commandData.append(0x1C)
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
        }
        commandData.append(0x1D)
        var  StartInt: Int = 0;
        let  PrintDensityNow: Int = 12;
        StartInt = PrintDensityNow+0;
        let  density_value = UInt8(PrintDensityNow)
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
        let queue = DispatchQueue(label: "com.example.printingQueue", attributes: .concurrent)
        let group = DispatchGroup()
        
         var  print_count: Int  = 0
         let  copystring = countTextField.text
         howmanycopies = Int(copystring!)
         for _ in 0..<howmanycopies! {
             cph.writeValue(commandData, for: charch, type: .withoutResponse)
         }
        bleManager?.ESCwrite(data: commandData, howmanycopy: howmanycopies)
            return commandData;
           }
    func convertGreyImgByFloyd(_ img: UIImage) -> UIImage? {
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
        let desiredWidth = img.size.width
        let desiredHeight = img.size.height
        guard let resultContext = CGContext(data: nil,
                                            width: Int(desiredWidth),
                                            height: Int(desiredHeight),
                                            bitsPerComponent: 8,
                                            bytesPerRow: 0,
                                            space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
            return nil
        }
        resultContext.draw(cgResult, in: CGRect(x: 0, y: 0, width: desiredWidth, height: desiredHeight))
        guard let result = resultContext.makeImage() else {
            return nil
        }
        let resultImage = UIImage(cgImage: result)
        return resultImage
    }
    func cropAndProcessImage(_ image: UIImage, targetWidth: CGFloat, targetHeight: CGFloat) -> UIImage? {
        guard let cgImage = image.cgImage else {
            return nil
        }
        let width = cgImage.width
        let height = cgImage.height
        var minX = 0
        var maxX = width
        var minY = 0
        var maxY = height
        for y in 0..<height {
            var hasBlackPixel = false
            for x in 0..<width {
                let pixel = getPixelColor(from: cgImage, atX: x, y: y)
                if isBlackPixel(pixel) {
                    hasBlackPixel = true
                    break
                }
            }
            if hasBlackPixel {
                minY = y
                break
            }
        }
        for y in (0..<height).reversed() {
            var hasBlackPixel = false
            for x in 0..<width {
                let pixel = getPixelColor(from: cgImage, atX: x, y: y)
                if isBlackPixel(pixel) {
                    hasBlackPixel = true
                    break
                }
            }
            if hasBlackPixel {
                maxY = y + 1
                break
            }
        }
        // Find minX and maxX
        for x in 0..<width {
            var hasBlackPixel = false
            for y in 0..<height {
                let pixel = getPixelColor(from: cgImage, atX: x, y: y)
                if isBlackPixel(pixel) {
                    hasBlackPixel = true
                    break
                }
            }
            if hasBlackPixel {
                minX = x
                break
            }
        }
        for x in (0..<width).reversed() {
            var hasBlackPixel = false
            for y in 0..<height {
                let pixel = getPixelColor(from: cgImage, atX: x, y: y)
                if isBlackPixel(pixel) {
                    hasBlackPixel = true
                    break
                }
            }
            if hasBlackPixel {
                maxX = x + 1
                break
            }
        }
        let croppedImage = cropImage(image, toRect: CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY))
        UIGraphicsBeginImageContextWithOptions(CGSize(width: targetWidth, height: targetHeight), true, 0.0)
        UIColor.white.setFill()
        UIRectFill(CGRect(origin: .zero, size: CGSize(width: targetWidth, height: targetHeight)))
        croppedImage.draw(in: CGRect(origin: .zero, size: CGSize(width: targetWidth, height: targetHeight)))
        if let newCroppedImage = UIGraphicsGetImageFromCurrentImageContext() {
            UIGraphicsEndImageContext()
            return newCroppedImage
        }
        return nil
    }
    func getPixelColor(from cgImage: CGImage, atX x: Int, y: Int) -> UIColor {
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * cgImage.width
        let bitsPerComponent = 8
        let bitmapData = cgImage.dataProvider?.data
        let bitmapByteCount = bytesPerRow * cgImage.height
        guard let data = CFDataGetBytePtr(bitmapData) else {
            return UIColor.black
        }
        let pixelInfo: Int = ((Int(cgImage.width) * y) + x) * bytesPerPixel
        let redByte = CGFloat(data[pixelInfo]) / CGFloat(255.0)
        let greenByte = CGFloat(data[pixelInfo + 1]) / CGFloat(255.0)
        let blueByte = CGFloat(data[pixelInfo + 2]) / CGFloat(255.0)
        let alpha = CGFloat(data[pixelInfo + 3]) / CGFloat(255.0)
        return UIColor(red: redByte, green: greenByte, blue: blueByte, alpha: alpha)
    }
    func isBlackPixel(_ color: UIColor) -> Bool {
        let colorComponents = color.cgColor.components
        let redComponent = colorComponents?[0] ?? 0
        let greenComponent = colorComponents?[1] ?? 0
        let blueComponent = colorComponents?[2] ?? 0
        let redThreshold: CGFloat = 0.2
        let greenThreshold: CGFloat = 0.2
        let blueThreshold: CGFloat = 0.2
        return redComponent <= redThreshold && greenComponent <= greenThreshold && blueComponent <= blueThreshold
    }

    func cropImage(_ image: UIImage, toRect rect: CGRect) -> UIImage {
        let croppedCGImage = image.cgImage?.cropping(to: rect)
        let croppedImage = UIImage(cgImage: croppedCGImage!)
        return croppedImage
    }

}
