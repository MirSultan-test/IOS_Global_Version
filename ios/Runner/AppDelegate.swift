import UIKit
import CoreBluetooth
import Flutter
import BackgroundTasks

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate , CBCentralManagerDelegate{
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
    }
    
    let textClassifier = TextClassification()
    let datamanagement = DataManagement()
    let multipleImage = MultipleImage()
    var bluetoothManager: CBCentralManager?
    
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
      let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
     let navigatorChannel = FlutterMethodChannel(name: "com.fluttertonative/navigateToCameraSDK", binaryMessenger:  controller.binaryMessenger)
      navigatorChannel.setMethodCallHandler ({
          [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
          //print(call.method)
          if call.method == "callforSharedData"
          {
              // Initialize ListOperation
              let listOperation = ListOperation(preferencesName: "ModelInformation", key: "userdetailsKey")
                    
                    // Retrieve the list of CompanyProductModel objects
                    var previousList = listOperation.getPreviousDataFromList() ?? []
                    
                    // Convert each CompanyProductModel to a dictionary [String: Any]
                    var convertedList: [[String: Any]] = []
                    for model in previousList {
                        convertedList.append(model.toDictionary())
                    }
              if convertedList.isEmpty{
                  let timestamp = Int(Date().timeIntervalSince1970)
                  var timeString = String(timestamp)
                  timeString = String(timeString.prefix(4))
                  var updateList: [CompanyProductModel] = []
                  let companyProductModel = CompanyProductModel(printerName: "9999", flag: "9999", time: timeString)
                  updateList.append(companyProductModel)
                  var previousList = updateList
                  var convertedList: [[String: Any]] = []
                  for model in previousList {
                      convertedList.append(model.toDictionary())
                  }
                  
                  result(convertedList)
              }
              else{
                  result(convertedList)
              }
              
          }
         else if call.method == "attendencemachineAndroidSDK" {
          print("SSSSSSSSS")
            
            
              var datalist: [String: [String]] = [:]

                          var maindata: [(key: String, value: [String])] = []
                          if let arguments = call.arguments as? Dictionary<String, Any>,
                             let imagesData = arguments["images"] as? [FlutterStandardTypedData],
                             let imageWidths = arguments["timeList"] as? [String]
                                      {
                              var processedImages: [Data] = []
                                       for imageData in imagesData {
                                           processedImages.append(imageData.data)
                                       }
                              if processedImages.count > 1 {
                                  //for three
                                  if let cgImage = self!.convertDataToRotatedImage(processedImages[0])
                                  {
                                      var datalist1 = self?.processImage(cgImage)
                                      var datalist2:[String] = []
                                      var datalist3:[String] = []
                                      print("KKKJJKJJJJJJJJJ")
                                      if let cgImage11 = self!.convertDataToRotatedImage(processedImages[1])
                                      {
                                          datalist2 = (self?.processImage(cgImage11))!
                                      }
                                      if let cgImage111 = self!.convertDataToRotatedImage(processedImages[2])
                                      {
                                          datalist3 = (self?.processImage(cgImage111))!
                                      }
                                      datalist1 = self?.filterListItems(datalist1!)
                                      datalist2 = (self?.filterListItems(datalist2))!
                                      datalist3 = (self?.filterListItems(datalist3))!
                                     var mainlist =  self!.multipleImage.mergeLists(list1: datalist1!, list2: datalist2, list3: datalist3)
                                      print("mainlist  \(mainlist)")
                                      result(mainlist)
                                      }
                                  //for three
                                  
                              }
                              else{
                                  //for one
                                  if let cgImage = self!.convertDataToRotatedImage(processedImages[0])
                                  {
                                      var datalist = self?.processImage(cgImage)
                                      datalist = self?.filterListItems(datalist!)
                                      var mainlist =  self!.multipleImage.mergeLists(list1: datalist!, list2: datalist!, list3: datalist!)
                                       print("mainlist  \(mainlist)")
                                      result(mainlist)
                                      }
                                  //for one
                              }
                              

                          }
              
              
          }
          else if call.method == "getSwiftNavigator" {
            
              if let arguments = call.arguments as? Dictionary<String, Any>,
                 let imagesData = arguments["imageBytes"] as? [FlutterStandardTypedData],
                 let width = arguments["imageWidth"] as? Int,
                 let language_code = arguments["language_code"] as? String,
                          let height = arguments["imageHeight"] as? Int {
                           // Process the list of images here
                  var processedImages: [Data] = []
                           for imageData in imagesData {
                               processedImages.append(imageData.data)
                              // print(processedImages)
                           }
                  self?.callNavigatorLabel(imagesData: processedImages, width: width, height: height, imageType: "1", printercategory: "cpcl", languageCode:language_code,rotation_value: 0)
                  print("Ariful Width \(width)")
                  print("Ariful Height \(height)")
              }
              
          } else if call.method == "checkBluetooth"{
              self?.bluetoothManager = CBCentralManager(delegate: self, queue: nil)
                      
                      DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                          let isBluetoothOn = self?.bluetoothManager?.state == .poweredOn
                          result(isBluetoothOn)
                      
                              }
          } else if call.method == "openBluetoothSettings"{
              
              if let url = URL(string: "App-Prefs:root=Bluetooth") {
                        UIApplication.shared.open(url, options: [:], completionHandler: nil)
                        result("Opened Bluetooth Settings")
                      } else {
                        result(FlutterError(code: "UNAVAILABLE",
                                            message: "Cannot open Bluetooth settings",
                                            details: nil))
                      }
              
          } else if call.method == "sendDataToDotPrinter" {
                      print("KKKKKKK")

                      if let arguments = call.arguments as? Dictionary<String, Any>,
                         let imagesData = arguments["images"] as? [FlutterStandardTypedData],
                                  let paper_size = arguments["paper_size"] as? Double,
                         var width = arguments["width"] as? Double,
                         let rotationDegree = arguments["rotationDegree"] as? Double,
                         let language_code = arguments["language_code"] as? String,
                         let musiccode = arguments["musiccode"] as? String,
                        var height = arguments["height"] as? Double {
                          var processedImages: [Data] = []
                                   for imageData in imagesData {
                                       processedImages.append(imageData.data)
                                   }
                          self?.callnavigateDotPrinter(imagesData: processedImages, width: width, height: height, imageType: "1", printercategory: "cpcl", languageCode:language_code,rotation_value: rotationDegree,paper_size: paper_size,music_code: musiccode)
                         
                          print("Ariful Height \(height)")
                      }
                  }
          else if call.method == "sendDataToDotPrinterlabel" {
                      print("KKKKKKK")

                      if let arguments = call.arguments as? Dictionary<String, Any>,
                         let imagesData = arguments["images"] as? [FlutterStandardTypedData],
                                  let paper_size = arguments["paper_size"] as? Double,
                         var width = arguments["width"] as? Double,
                         let rotationDegree = arguments["rotationDegree"] as? Double,
                         let language_code = arguments["language_code"] as? String,
                         let musiccode = arguments["musiccode"] as? String,
                        var height = arguments["height"] as? Double {
                          var processedImages: [Data] = []
                                   for imageData in imagesData {
                                       processedImages.append(imageData.data)
                                   }
                          self?.callnavigateDotPrinter(imagesData: processedImages, width: width, height: height, imageType: "1", printercategory: "cpcl", languageCode:language_code,rotation_value: rotationDegree,paper_size: paper_size,music_code: musiccode)
                         
                          print("Ariful Height \(height)")
                      }
                  }
          else if call.method == "getSwiftNavigator2" {
             
          }
          else if call.method == "getSwiftNavigator5" {

             // print("Hello5")

              if let arguments = call.arguments as? Dictionary<String, Any>,
                 let imagesData = arguments["images"] as? [FlutterStandardTypedData],
                          let width = arguments["width"] as? Int,
                 let rotationDegree = arguments["rotationDegree"] as? Int,
                 let language_code = arguments["language_code"] as? String,
                          let height = arguments["height"] as? Int {
                           // Process the list of images here
                  var processedImages: [Data] = []
                           for imageData in imagesData {
                               processedImages.append(imageData.data)
                              // print(processedImages)
                           }
                  self?.callNavigatorPdf(imagesData: processedImages, width: width, height: height, imageType: "1", printercategory: "cpcl", languageCode:language_code,rotation_value: rotationDegree)
                  print("Ariful Width \(width)")
                  print("Ariful Height \(height)")
              }
          }
          else{
             
              if call.method == "getFilePath"
              {
                  let filePath = "path/to/your/file.pdf"
                  result(filePath)
              }
              
          }

      })
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
   
    //获取分享地址 get share url
    override func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        if let tmpURL = moveFileToTmp(for: url) {
            let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
            let filePathChannel = FlutterMethodChannel(name: "com.fluttertonative/navigateToCameraSDK",binaryMessenger: controller.binaryMessenger)
            filePathChannel.invokeMethod("getFilePath", arguments: tmpURL.path)
        } else {
            let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
            let filePathChannel = FlutterMethodChannel(name: "com.fluttertonative/navigateToCameraSDK",binaryMessenger: controller.binaryMessenger)
            filePathChannel.invokeMethod("getFilePath", arguments: url.path)
        }
      return true
    }
    
    //获取文档权限，并且复制到临时文件夹 get file 
    private func moveFileToTmp(for fileURL: URL) -> URL? {
        let tmpDirectory = FileManager.default.temporaryDirectory
        let destinationURL = tmpDirectory.appendingPathComponent(fileURL.lastPathComponent)

        let fileManager = FileManager.default
        var success = false
        
        if fileURL.startAccessingSecurityScopedResource() {
            defer { fileURL.stopAccessingSecurityScopedResource() }
            
            do {
                if fileManager.fileExists(atPath: destinationURL.path) {
                    try fileManager.removeItem(at: destinationURL)
                }
                try fileManager.copyItem(at: fileURL, to: destinationURL)
                //print("File copied to: \(destinationURL.path)")
                success = true
            } catch {
                print("Failed to copy file: \(error)")
            }
        } else {
            print("Failed to start accessing security scoped resource.")
        }

        return success ? destinationURL : nil
    }
  
    
    
    private func callNavigatorLabel(imagesData: [Data], width: Int, height: Int, imageType: String?, printercategory: String?, languageCode: String?, rotation_value: Int?) {
print("two\(imagesData)")
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let secondController = storyboard.instantiateViewController(withIdentifier: "lebel_withhhh") as! LabelWithFullController
        secondController.allpdfimages = imagesData
        secondController.languageCode = languageCode
        secondController.imageWidth = width
        secondController.imageHeight = height
        secondController.printercategory = printercategory
        secondController.rotationDegree  = rotation_value
        window?.rootViewController?.present(secondController, animated: true, completion: nil)

        }
    private func callNavigatorPdf(imagesData: [Data], width: Int, height: Int, imageType: String?, printercategory: String?, languageCode: String?, rotation_value: Int?) {
print("two\(imagesData)")
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let secondController = storyboard.instantiateViewController(withIdentifier: "pdf_full_22") as! PDFBufferCompleteController
        secondController.allpdfimages = imagesData
        secondController.languageCode = languageCode
        secondController.imageWidth = width
        secondController.imageHeight = height
        secondController.printercategory = printercategory
        secondController.rotationDegree  = rotation_value
        window?.rootViewController?.present(secondController, animated: true, completion: nil)

        }
    private func callnavigateDotPrinter(imagesData: [Data], width: Double, height: Double, imageType: String?, printercategory: String?, languageCode: String?, rotation_value: Double?,paper_size: Double?,music_code: String?) {
        if let image = convertDataToRotatedImage(imagesData[0])
        {
            print("LKKKK")
            print(Double((image.cgImage?.width)!))
            print(Double((image.cgImage?.height)!))
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
                                       let secondController = storyboard.instantiateViewController(withIdentifier: "FULLY") as! DotPrinterFullyViewController
                       secondController.dotVariable.allpdfimages = imagesData
                                       secondController.languageCode = languageCode
                               secondController.dotVariable.paper_size = paper_size!
                               secondController.dotVariable.width =  Double((image.cgImage?.width)!)
                               secondController.dotVariable.height = Double((image.cgImage?.height)!)
                               secondController.dotVariable.rotation_value = rotation_value!
            secondController.musiccode = music_code!
                                       window?.rootViewController?.present(secondController, animated: true, completion: nil)
            
        }
        else {
            print("KKKKK")
        }
          
      }
    func convertDataToRotatedImage(_ data: Data) -> UIImage? {
          if let originalImage = UIImage(data: data) {
              let rotationAngle: CGFloat = CGFloat(0) * .pi / 180.0
              UIGraphicsBeginImageContextWithOptions(originalImage.size, false, originalImage.scale)
              guard let context = UIGraphicsGetCurrentContext() else {
                  return nil
              }
              context.translateBy(x: originalImage.size.width / 2.0, y: originalImage.size.height / 2.0)
              context.rotate(by: rotationAngle)
              context.translateBy(x: -originalImage.size.width / 2.0, y: -originalImage.size.height / 2.0)
              originalImage.draw(at: .zero)
              let rotatedImage = UIGraphicsGetImageFromCurrentImageContext()
              UIGraphicsEndImageContext()
              return rotatedImage
          }
          return nil
      }
    func filterListItems(_ items: [String], maxColonCount: Int = 1) -> [String] {
        return items.filter { item in
            let colonCount = item.reduce(0) { count, char in
                char == ":" ? count + 1 : count
            }
            return colonCount <= maxColonCount
        }
    }
    func processTimeData(_ input: String) -> (filteredData: [String], removedIndexes: [Int]) {
        var dataArray = input.components(separatedBy: "\n")
        dataArray = dataArray.filter { !$0.isEmpty }
        var removedIndexes: [Int] = []
        for (index, line) in dataArray.enumerated() {
            if !line.contains(":") {
                removedIndexes.append(index)
            }
        }
        let filteredArray = dataArray.filter { $0.contains(":") }
        return (filteredArray, removedIndexes)
    }
    func filterTimeFormatLines(input: String) -> (filteredLines: [String], removedIndices: [Int]) {
        let lines = input.components(separatedBy: .newlines)
        var filteredLines: [String] = []
        var removedIndices: [Int] = []
        let timePattern = "\\b\\d{3,4}:\\d{1,2}\\b"
        let regex = try! NSRegularExpression(pattern: timePattern)
        for (index, line) in lines.enumerated() {
            let range = NSRange(line.startIndex..<line.endIndex, in: line)
            let matches = regex.matches(in: line, range: range)
            if matches.isEmpty {
                removedIndices.append(index)
            } else {
                filteredLines.append(line)
            }
        }
        
        return (filteredLines, removedIndices)
    }
    func processImage(_ cgImage : UIImage) -> [String]{
        var combinedList: [String] = []
        var finalResultFromSDK: [String] = []
        var     afterdataManagement: [[String]] = []
        self.textClassifier.recognizeTextSub(from: cgImage.cgImage!) { extracttext, xcordinated in
            if extracttext == "0" {
                print("No text recognized or an error occurred.")
            } else {
              

                print("finaldatelist \(extracttext)")
               print("finaldatelist \(xcordinated)")
               //datamanagement Task
             /*
              var dataarray = extracttext.components(separatedBy: "\n")
              dataarray = dataarray.filter { $0.contains(":") }
              dataarray = dataarray.filter { !$0.isEmpty }
              */
               /*
                let result_processTimeData  = self.processTimeData(extracttext)
                var dataarray = result_processTimeData.filteredData
                print("Removed indexes:", result_processTimeData.removedIndexes)
                print("filteredData :  ", result_processTimeData.filteredData)
                */
                /*
                 var cordinatedarray = xcordinated.components(separatedBy: " ")
                 cordinatedarray = cordinatedarray.filter { !$0.isEmpty }
                 */
                let result_processTimeData  = self.filterTimeFormatLines(input: extracttext)
                let dataarray = result_processTimeData.filteredLines
                print("Removed indexes:", result_processTimeData.removedIndices)
                print("filteredData :  ", result_processTimeData.filteredLines)
                var cordinatedarray = xcordinated.components(separatedBy: " ")
                cordinatedarray = cordinatedarray.filter { !$0.isEmpty }
                cordinatedarray = cordinatedarray.enumerated().filter { !result_processTimeData.removedIndices.contains($0.offset) }.map { $0.element }
              //  cordinatedarray  = self.filterArrayByDifference(cordinatedarray, threshold: 6)
                let groupedData = self.datamanagement.createSubArrayGroups(from: cordinatedarray, differenceThreshold: 2)
                let result = self.datamanagement.workingOnebyoneArray(groupedData: groupedData, cordinatedarray: cordinatedarray, dataarray: dataarray)
                let datamanagementTaskList = self.datamanagement.createArrayOfArrays(result)
                afterdataManagement = (self.datamanagement.splitArrayElements(datamanagementTaskList))
                afterdataManagement = afterdataManagement.map { $0.filter { $0.count >= 2 } }
                afterdataManagement = afterdataManagement.map { $0.filter { $0.count > 5 } }
                afterdataManagement = (self.datamanagement.formatTimeLists(afterdataManagement))
                print("groupedData \(groupedData)")
                print("afterdataManagement \(afterdataManagement)")
                //Data management Task
               //Date Management Task
                let datelistfromArrays = self.datamanagement.extractFirstTwoDigits(from: afterdataManagement)
                var dateListFromImage  = self.datamanagement.elementsRepeatingMoreThanThreeTimes(from: datelistfromArrays)
                dateListFromImage  = self.datamanagement.repeatElements(dateListFromImage, times: 6)
               // print(dateListFromImage)
                //Date Management Task
                
                //Time Management Task
               
                let userDataGiven = ["08:00", "12:00", "13:00","17:00", "18:00", "20:00"]
                let timerangelist = self.datamanagement.createRange(userdataGiven: userDataGiven)
                let datelist = self.datamanagement.convertTimeArraysToFormatted(timeArrays: afterdataManagement)
                //print(" afterdataManagement \(datelist)")
                let datelistwithrange = self.datamanagement.checkingTimeRange(timelistResult: datelist,rangelist: timerangelist)
                let timeListFromImage = datelistwithrange.flatMap { $0 }
               // print("timeListFromImage \(timeListFromImage.count) \\n \(timeListFromImage)")
               // print("dateListFromImage \(dateListFromImage.count)  \\n \(dateListFromImage)")
                if timeListFromImage.count >= dateListFromImage.count{
                    for (index, date) in dateListFromImage.enumerated() {
                        if index < timeListFromImage.count {
                            var combined = "\(date)\(timeListFromImage[index])"
                            if(combined.count > 7)
                            {
                                combined = combined //+ "(80%)"
                            }
                            else   if(combined.count < 7)
                            {
                                combined = combined// + "(80%)"
                            }
                            else{
                                combined = combined //+ "(100%)"
                            }
                            combinedList.append(combined)
                            
                        }
                    }
                    print("combinedList \(combinedList)")
                }
                else {
                    combinedList.removeAll()
                    combinedList.append("Please take image again")
                }
                
                //Time Management Task
                
             
            }
            
        }
        return combinedList
       
    }
    func filterArrayByDifference(_ array: [String], threshold: Int) -> [String] {
        var intArray = array.compactMap { Int($0) }
        var index = 0
        while index < intArray.count - 1 {
            if intArray[index] - intArray[index + 1] > threshold {
                intArray.remove(at: index)
            } else {
                index += 1
            }
        }
        return intArray.map { String($0) }
    }

}

