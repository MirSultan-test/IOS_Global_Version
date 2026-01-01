import UIKit
import CoreBluetooth
import Flutter
import BackgroundTasks

@main
@objc class AppDelegate: FlutterAppDelegate {


    let textClassifier = TextClassification()
    let datamanagement = DataManagement()
    let multipleImage = MultipleImage()

    var lastFilePath = String.init("");
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
      let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
     let navigatorChannel = FlutterMethodChannel(name: "com.fluttertonative/navigateToCameraSDK", binaryMessenger:  controller.binaryMessenger)
      navigatorChannel.setMethodCallHandler ({
          [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in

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
                    else if call.method == "is24HourFormat" {
                        let formatter = DateFormatter()
                        formatter.locale = Locale.current
                        formatter.timeStyle = .short
                        let dateString = formatter.string(from: Date())

                        // If the formatted string contains AM or PM, it's a 12-hour format
                        let is24Hour = !(dateString.contains("AM") || dateString.contains("PM"))
                        result(is24Hour)
                    }
                    else if call.method == "checkBluetoothPermission" {
                                  let centralManager = CBCentralManager(delegate: nil, queue: nil, options: [CBCentralManagerOptionShowPowerAlertKey: false])
                                  switch centralManager.authorization {
                                  case .allowedAlways:
                                      result(true)  // Permission granted
                                  case .denied, .restricted:
                                      result(false) // Permission denied or restricted
                                  case .notDetermined:
                                      result(false)
                                  @unknown default:
                                      result(false)
                                  }
                              }
                              else if call.method == "openBluetoothSettings" {
                                      if let url = URL(string: "App-Prefs:root=Bluetooth") {
                                        if UIApplication.shared.canOpenURL(url) {
                                          UIApplication.shared.open(url, options: [:], completionHandler: nil)
                                          result(nil)
                                        } else {
                                          result(FlutterError(code: "UNAVAILABLE", message: "Cannot open Bluetooth settings", details: nil))
                                        }
                                      }
                                    } else if call.method == "openLocationSettings" {
                                      // Open the app-specific location settings
                                      if let url = URL(string: UIApplication.openSettingsURLString) {
                                        if UIApplication.shared.canOpenURL(url) {
                                          UIApplication.shared.open(url, options: [:], completionHandler: nil)
                                          result(nil)
                                        } else {
                                          result(FlutterError(code: "UNAVAILABLE", message: "Cannot open Location settings", details: nil))
                                        }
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
                              print("yyyy_yyyy")
                              print(imageWidths)
                              if processedImages.count > 1 {
                                  //for three
                                  if let cgImage = self!.convertDataToRotatedImage(processedImages[0])
                                  {
                                      var datalist1 = self?.processImage(cgImage,angenl_getTimelist:imageWidths)
                                      var datalist2:[String] = []
                                      var datalist3:[String] = []
                                      print("KKKJJKJJJJJJJJJ")
                                      if let cgImage11 = self!.convertDataToRotatedImage(processedImages[1])
                                      {
                                          datalist2 = (self?.processImage(cgImage11,angenl_getTimelist:imageWidths))!
                                      }
                                      if let cgImage111 = self!.convertDataToRotatedImage(processedImages[2])
                                      {
                                          datalist3 = (self?.processImage(cgImage111,angenl_getTimelist:imageWidths))!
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
                                      var datalist = self?.processImage(cgImage,angenl_getTimelist:imageWidths)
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
              //2025-07-26 by angenl========================

//              if let arguments = call.arguments as? Dictionary<String, Any>,
//                 let imagesData = arguments["imageBytes"] as? [FlutterStandardTypedData],
//                 let width = arguments["imageWidth"] as? Int,
//                 let language_code = arguments["language_code"] as? String,
//                          let height = arguments["imageHeight"] as? Int {
//                           // Process the list of images here
//                  var processedImages: [Data] = []
//                           for imageData in imagesData {
//                               processedImages.append(imageData.data)
//                              // print(processedImages)
//                           }
//                  self?.callNavigatorLabel(imagesData: processedImages, width: width, height: height, imageType: "1", printercategory: "cpcl", languageCode:language_code,rotation_value: 0)
//                  print("Ariful Width \(width)")
//                  print("Ariful Height \(height)")
//              }
              if let arguments = call.arguments as? Dictionary<String, Any>,
                 let imagesData = arguments["images"] as? [FlutterStandardTypedData],
                          let width = arguments["width"] as? Int,
                 let rotationDegree = arguments["rotationDegree"] as? Int,
                 let language_code = arguments["language_code"] as? String,
                 var getThermalBlueToothName: String? = "PL-TP870SPRO-1E4B(BLE)",
                 var printercategory: String?="cpcl",
                 //var printercategory=arguments["printercategory"],
                 //var getThermalBlueToothName=arguments["getThermalBlueToothName"],
                          let height = arguments["height"] as? Int {
                           // Process the list of images here
                  var processedImages: [Data] = []
                           for imageData in imagesData {
                               processedImages.append(imageData.data)
                              // print(processedImages)
                           }
                  self?.callNavigatorPdf(imagesData: processedImages, width: width, height: height, imageType: "1", printercategory: printercategory, languageCode:language_code,rotation_value: rotationDegree,getThermalBlueToothName:getThermalBlueToothName)
                  print("Ariful Width \(width)")
                  print("Ariful Height \(height)")
              }
              //==================================================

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
                      print("come to sdk")

                      if let arguments = call.arguments as? Dictionary<String, Any>,
                         let imagesData = arguments["images"] as? [FlutterStandardTypedData],
                                  let paper_size = arguments["paper_size"] as? Double,
                         var width = arguments["width"] as? Double,
                         let rotationDegree = arguments["rotationDegree"] as? Double,
                         let language_code = arguments["language_code"] as? String,
                         let musiccode = arguments["musiccode"] as? String,
                         //var getDotIpAddress = self?.extractFirstIPAddress(from: arguments["getDotIpAddress"] as? String),
                         var getDotIpAddress = self?.extractFirstIPAddress(from: arguments["getDotIpAddress"] as? String)
                             ?? arguments["getDotIpAddress"] as? String,
                         //var getDotIpAddress: String? = "192.168.0.115",
                                  var height = arguments["height"] as? Double {
                                   // Process the list of images here
                          print(imagesData)
                          var processedImages: [Data] = []
                                   for imageData in imagesData {
                                       processedImages.append(imageData.data)
                                   }

                          self?.callnavigateDotPrinter(imagesData: processedImages, width: width, height: height, imageType: "1", printercategory: "cpcl", languageCode:language_code,rotation_value: rotationDegree,paper_size: paper_size,music_code: musiccode,getDotIpAddress:getDotIpAddress)
                          print("Ariful Height \(height)")
                      }
                  }

          else if call.method == "getSwiftNavigator2" {

             // print("Hello")
          }
          else if call.method == "getSwiftNavigator5" {

             // print("Hello5")

//              if let arguments = call.arguments as? Dictionary<String, Any>,
//                 let imagesData = arguments["images"] as? [FlutterStandardTypedData],
//                          let width = arguments["width"] as? Int,
//                 let rotationDegree = arguments["rotationDegree"] as? Int,
//                 let language_code = arguments["language_code"] as? String,
//                 //var getThermalBlueToothName: String? = "PL-TP870SPRO-1E4B(BLE)",
//                 //var printercategory: String?="cpcl",
//                 var printercategory=arguments["printercategory"] as? String ,
//                 var getThermalBlueToothName = (arguments["getThermalBlueToothName"] as? String ?? "") + "(BLE)",
//                          let height = arguments["height"] as? Int {
//                           // Process the list of images here
//                  var processedImages: [Data] = []
//                           for imageData in imagesData {
//                               processedImages.append(imageData.data)
//                              // print(processedImages)
//                           }
//                  self?.callNavigatorPdf(imagesData: processedImages, width: width, height: height, imageType: "1", printercategory: printercategory, languageCode:language_code,rotation_value: rotationDegree,getThermalBlueToothName:getThermalBlueToothName)
//                  print("Ariful Width \(width)")
//                  print("Ariful Height \(height)")
//              }
              if let arguments = call.arguments as? [String: Any],
                 let imagesData = arguments["images"] as? [FlutterStandardTypedData],
                 let width = arguments["width"] as? Int,
                 let height = arguments["height"] as? Int,
                 let rotationDegree = arguments["rotationDegree"] as? Int,
                 let languageCode = arguments["language_code"] as? String,
                 let printercategory = arguments["printercategory"] as? String,
                 var getThermalIpAddress = self?.extractFirstIPAddress(from: arguments["getThermalBlueToothName"] as? String)
                     ?? arguments["getThermalBlueToothName"] as? String,
                 let thermalNameRaw = arguments["getThermalBlueToothName"] as? String{

                  //let getThermalBlueToothName = thermalNameRaw + "(BLE)"
                  let getThermalBlueToothName = getThermalIpAddress
                  var processedImages: [Data] = []
                  for imageData in imagesData {
                      processedImages.append(imageData.data)
                  }

                  self?.callNavigatorPdf(
                      imagesData: processedImages,
                      width: width,
                      height: height,
                      imageType: "1",
                      printercategory: printercategory,
                      languageCode: languageCode,
                      rotation_value: rotationDegree,
                      getThermalBlueToothName: getThermalBlueToothName
                  )

                  print("Width: \(width), Height: \(height)")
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




    func extractFirstIPAddress(from text: String?) -> String? {
        guard let text = text else { return nil }

        let pattern = #"(?:(?:25[0-5]|2[0-4][0-9]|1?[0-9]{1,2})\.){3}(?:25[0-5]|2[0-4][0-9]|1?[0-9]{1,2})"#

        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }

        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        if let match = regex.firstMatch(in: text, options: [], range: range),
           let matchRange = Range(match.range, in: text) {
            return String(text[matchRange])
        }

        return nil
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
                print("File copied to: \(destinationURL.path)")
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
    private func callNavigatorPdf(imagesData: [Data], width: Int, height: Int, imageType: String?, printercategory: String?, languageCode: String?, rotation_value: Int?,getThermalBlueToothName: String?) {
print("two\(imagesData)")
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let secondController = storyboard.instantiateViewController(withIdentifier: "pdf_full_22") as! PDFBufferCompleteController
        secondController.allpdfimages = imagesData
        secondController.languageCode = languageCode
        secondController.imageWidth = width
        secondController.imageHeight = height
        secondController.printercategory = printercategory
        secondController.commandFromAPI = printercategory!
        secondController.rotationDegree  = rotation_value
        secondController.getThermalBlueToothName=getThermalBlueToothName!
        window?.rootViewController?.present(secondController, animated: true, completion: nil)

        }
//    private func callnavigateDotPrinter(imagesData: [Data], width: Double, height: Double, imageType: String?, printercategory: String?, languageCode: String?, rotation_value: Double?,paper_size: Double?) {
//        if let image = convertDataToRotatedImage(imagesData[0])
//        {
//            print("LKKKK")
//            print(Double((image.cgImage?.width)!))
//            print(Double((image.cgImage?.height)!))
//            let storyboard = UIStoryboard(name: "Main", bundle: nil)
//                                       let secondController = storyboard.instantiateViewController(withIdentifier: "FULLY") as! DotPrinterFullyViewController
//                       secondController.dotVariable.allpdfimages = imagesData
//                                       secondController.languageCode = languageCode
//                               secondController.dotVariable.paper_size = paper_size!
//                               secondController.dotVariable.width =  Double((image.cgImage?.width)!)
//                               secondController.dotVariable.height = Double((image.cgImage?.height)!)
//                               secondController.dotVariable.rotation_value = rotation_value!
//                                       window?.rootViewController?.present(secondController, animated: true, completion: nil)
//
//        }
//        else {
//            print("KKKKK")
//        }
//
//      }
    private func callnavigateDotPrinter(imagesData: [Data], width: Double, height: Double, imageType: String?, printercategory: String?, languageCode: String?, rotation_value: Double?,paper_size: Double?,music_code: String?,getDotIpAddress:String?) {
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
            secondController.getDotIpAddress=getDotIpAddress!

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

    func processImage(_ cgImage : UIImage, angenl_getTimelist: [String]) -> [String]{
        var combinedList: [String] = []
        var finalResultFromSDK: [String] = []
        var     afterdataManagement: [[String]] = []
        self.textClassifier.recognizeTextSub(from: cgImage.cgImage!) { extracttext, xcordinated in
            if extracttext == "0" {
                print("No text recognized or an error occurred.")
            } else {


                print("finaldatelist \(extracttext)")
               print("finaldatelist \(xcordinated)")
                print("kkkkkkkkk_kkkkkkk")
               //datamanagement Task
                var dataarray = extracttext.components(separatedBy: "\n")
                dataarray = dataarray.filter { !$0.isEmpty }
                var cordinatedarray = xcordinated.components(separatedBy: " ")
                cordinatedarray = cordinatedarray.filter { !$0.isEmpty }
                let groupedData = self.datamanagement.createSubArrayGroups(from: cordinatedarray, differenceThreshold: 2)
                let result = self.datamanagement.workingOnebyoneArray(groupedData: groupedData, cordinatedarray: cordinatedarray, dataarray: dataarray)
                let datamanagementTaskList = self.datamanagement.createArrayOfArrays(result)
                afterdataManagement = (self.datamanagement.splitArrayElements(datamanagementTaskList))
                afterdataManagement = afterdataManagement.map { $0.filter { $0.count >= 2 } }
                afterdataManagement = (self.datamanagement.formatTimeLists(afterdataManagement))
                print("mmmmm_mmmmm")
                print(afterdataManagement)
                //Data management Task
               //Date Management Task
                let datelistfromArrays = self.datamanagement.extractFirstTwoDigits(from: afterdataManagement)
                var dateListFromImage  = self.datamanagement.elementsRepeatingMoreThanThreeTimes(from: datelistfromArrays)
                dateListFromImage  = self.datamanagement.repeatElements(dateListFromImage, times: 6)
                print("pppppp_pppppp")
                print(dateListFromImage)
                print("nnnnn_nnnnnnn")
                //Date Management Task

                //Time Management Task
                let userDataGiven = angenl_getTimelist;//["08:00", "12:00", "13:00","17:00", "18:00", "20:00"]

                let timerangelist = self.datamanagement.createRange(userdataGiven: userDataGiven)
                print(userDataGiven)
                print("tttt_tttt")
                print(timerangelist)
                let datelist = self.datamanagement.convertTimeArraysToFormatted(timeArrays: afterdataManagement)
                let datelistwithrange = self.datamanagement.checkingTimeRange(timelistResult: datelist,rangelist: timerangelist)
                let timeListFromImage = datelistwithrange.flatMap { $0 }
                print("timeListFromImage \(timeListFromImage.count) \\n \(timeListFromImage)")
                print("dateListFromImage \(dateListFromImage.count)  \\n \(dateListFromImage)")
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
}
