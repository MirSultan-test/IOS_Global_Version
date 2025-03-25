//
//  DocumentPrintUIExtensions.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import Foundation
//
//  DocumentPrintUIExtensions.swift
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
//for view
extension PDFFullViewController {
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
        scrollView.backgroundColor = UIColor.white
        
    }
    
   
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
    func Makezero(){
        var   zero = "0"
        saveTextToUserDefaults(text: zero, key: "print_zero")
    }
    @objc func toolbarTapped() {
            // Handle toolbar tap
        discoveredPeripherals.removeAll()
        discoveredPeripheralIdentifiers.removeAll()
        disconnectFromPeripheral()
        clearList()
        if(manager.isScanning)
        {
            manager.stopScan()
        }
       Makezero()
        
        self.dismiss(animated: true, completion: nil)
        }
    @objc func leftButtonTapped() {
        // Handle left button tap
        discoveredPeripherals.removeAll()
        discoveredPeripheralIdentifiers.removeAll()
        disconnectFromPeripheral()
        clearList()
        Makezero()
        if(manager.isScanning)
        {
            manager.stopScan()
        }
       
        self.dismiss(animated: true, completion: nil)
    }

    @objc func rightButtonTapped() {
        // Handle right button tap
        discoveredPeripherals.removeAll()
       disconnectFromPeripheral()
        discoveredPeripheralIdentifiers.removeAll()
       clearList()
       Makezero()
        if(manager.isScanning)
        {
            manager.stopScan()
        }
        
        self.dismiss(animated: true, completion: nil)
    }
    //let imageView = UIImageView(image: UIImage(named: "dolphin"))
   
    func  clearList()
    {
        // Check if the array is not empty
        if !allpdfimages.isEmpty {
            // The array is not empty
           // print("allpdfimages is not empty")

            // Clean the array by removing all elements
            allpdfimages.removeAll()

            // Now, check again if the array is empty
            if allpdfimages.isEmpty {
              //  print("allpdfimages is empty after cleaning")
            } else {
                //print("allpdfimages is not empty after cleaning")
            }
        } else {
            // The array is already empty
            //print("allpdfimages is already empty")
        }

    }
    func addImageView() {
        scrollView.addSubview(imageView)

        // Set up image view layout constraints
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 300),
            imageView.heightAnchor.constraint(equalToConstant: 200),
            imageView.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            imageView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 60 + 50), // 60 is the toolbar height, 50 is the distance from the toolbar
        ])

        // Create and add a label to the top-right corner of the imageView
        
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "in"
        label.textColor = .black
        label.font = UIFont.systemFont(ofSize: 12)
        
        imageView.addSubview(label)

        // Set up label layout constraints
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 8), // Adjust the top space as needed
            label.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -8), // Adjust the trailing space as needed
        ])
    }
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
    
//    func fetchModelNo(completion: @escaping ([String]) -> Void) {
//        // API URL
//        guard let url = URL(string: "https://grozziie.zjweiting.com:8033/tht/allModelInfo") else {
//            print("Invalid URL")
//            completion([])
//            return
//        }
//
//        // Create the request
//        var request = URLRequest(url: url)
//        request.httpMethod = "GET"
//
//        // Create URLSession
//        let session = URLSession.shared
//
//        // Make the request
//        let task = session.dataTask(with: request) { (data, response, error) in
//            // Check for errors
//            if let error = error {
//                print("Error: \(error.localizedDescription)")
//                completion([])
//                return
//            }
//
//            // Check if data is available
//            guard let data = data else {
//                print("No data received")
//                completion([])
//                return
//            }
//
//            // Parse the JSON response
//            do {
//                var modelNoList: [String] = []
//
//                let json = try JSONSerialization.jsonObject(with: data, options: [])
//                if let models = json as? [[String: Any]] {
//                    for model in models {
//                        if let modelNo = model["modelNo"] as? String {
//                            modelNoList.append(modelNo)
//                        }
//                    }
//                }
//
//                completion(modelNoList)
//            } catch {
//                print("Error parsing JSON: \(error.localizedDescription)")
//                completion([])
//            }
//        }
//
//        // Start the task
//        task.resume()
//    }
    func fetchModelNo(completion: @escaping ([String]) -> Void) {
        let urlString = "https://grozziieget.zjweiting.com:8033/tht/allModelInfo"
        
        // 1. URL 转换失败 => 直接回退本地
        guard let url = URL(string: urlString) else {
            if let storedList = UserDefaults.standard.array(forKey: "ModelNoListKey") as? [String],
               !storedList.isEmpty {
                completion(storedList)
            } else {
                completion([])
            }
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        let session = URLSession.shared
        let task = session.dataTask(with: request) { data, response, error in
            
            // 2. 网络请求报错 => 回退本地
            if let error = error {
                print("Error: \(error.localizedDescription)")
                if let storedList = UserDefaults.standard.array(forKey: "ModelNoListKey") as? [String],
                   !storedList.isEmpty {
                    completion(storedList)
                } else {
                    completion([])
                }
                return
            }
            
            // 3. data 为空 => 回退本地
            guard let data = data else {
                print("No data received")
                if let storedList = UserDefaults.standard.array(forKey: "ModelNoListKey") as? [String],
                   !storedList.isEmpty {
                    completion(storedList)
                } else {
                    completion([])
                }
                return
            }
            
            // 4. JSON 解析
            do {
                var modelNoList: [String] = []
                let json = try JSONSerialization.jsonObject(with: data, options: [])
                
                if let models = json as? [[String: Any]] {
                    for model in models {
                        if let modelNo = model["modelNo"] as? String {
                            modelNoList.append(modelNo)
                        }
                    }
                }
                
                // 5. 判断服务器返回的 modelNoList 是否为空
                if !modelNoList.isEmpty {
                    // 若非空，则先判断本地是否已有非空数据
                    if let storedList = UserDefaults.standard.array(forKey: "ModelNoListKey") as? [String],
                       !storedList.isEmpty {
                        // 本地已有非空列表 => 不覆盖
                        print("本地已有非空数据，不再覆盖。")
                        // 仍然把服务器返回的数据回调给调用者
                        completion(modelNoList)
                    } else {
                        // 本地没有或为空 => 存储服务器数据
                        UserDefaults.standard.set(modelNoList, forKey: "ModelNoListKey")
                        completion(modelNoList)
                    }
                } else {
                    // 服务器返回空数组 => 回退本地
                    if let storedList = UserDefaults.standard.array(forKey: "ModelNoListKey") as? [String],
                       !storedList.isEmpty {
                        completion(storedList)
                    } else {
                        completion([])
                    }
                }
                
            } catch {
                // 解析出错 => 回退本地
                print("Error parsing JSON: \(error.localizedDescription)")
                if let storedList = UserDefaults.standard.array(forKey: "ModelNoListKey") as? [String],
                   !storedList.isEmpty {
                    completion(storedList)
                } else {
                    completion([])
                }
            }
        }
        task.resume()
    }
    @objc func statusViewTapped() {
        // Handle the tap gesture on the statusView
      //  print("KKKK")
        //print(languageCode)
        if manager.isScanning {
            manager.stopScan()
        }
        print("ArifulIslam")
        fetchModelNo { modelNoList in
            print("Model No List: \(modelNoList)")
            DispatchQueue.main.async {
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let secondController = storyboard.instantiateViewController(withIdentifier: "esc_table") as! TableviewForEscController
                secondController.languageCode = self.languageCode
                secondController.allapidata = modelNoList
                self.present(secondController, animated: true, completion: nil)
                print("getttt")
            }
            // Do further processing with the modelNoList
           
        }
        
    }
    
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
      //  print("Decrease button tapped")
        print_copy_minus_func()
    }

    @objc func increaseButtonTapped() {
        // Handle increase button tap
        //print("Increase button tapped")
        print_copy_plus_func()
    }
    func print_copy_plus_func(){
        //print("hellow")
        labelText = countTextField.text!
       
        if let intValue2 = Int(labelText) {
            // The conversion was successful, and intValue now contains the integer value.
          //  print("Integer value: \(intValue2)")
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
            ///print("Integer value: \(intValue)")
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
            //print("Conversion to Int failed")
        }
    }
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
    //show image
      func showImage() {
          if currentIndex < allpdfimages.count {
              if let image = convertDataToRotatedImage(allpdfimages[currentIndex]) {
                  imageView.image = image
                  imageView.contentMode = .scaleAspectFit
                  imageView.clipsToBounds = true

                  // Update the index label
                  updateIndexLabel()
                  
              }
          }
      }

      @objc func imageViewTapped() {
          // Handle tap on imageView
          advanceImage()
      }

      func advanceImage() {
          currentIndex += 1

          if currentIndex >= allpdfimages.count {
              currentIndex = 0
          }

          // Update the index label
          updateIndexLabel()

          showImage()
      }
    func updateIndexLabel() {
        let totalImages = allpdfimages.count
        let currentIndexToShow = currentIndex + 1
        label.text = "\(currentIndexToShow)/\(totalImages)"
    }
    //rotate image
    func convertDataToRotatedImage(_ data: Data) -> UIImage? {
        if let originalImage = UIImage(data: data) {
            // Set the rotation angle in radians (20 degrees)
            let rotationAngle: CGFloat = CGFloat(rotationDegree!) * .pi / 180.0

            // Create a rotated image context
            UIGraphicsBeginImageContextWithOptions(originalImage.size, false, originalImage.scale)
            guard let context = UIGraphicsGetCurrentContext() else {
                return nil
            }

            // Apply the rotation transform to the context
            context.translateBy(x: originalImage.size.width / 2.0, y: originalImage.size.height / 2.0)
            context.rotate(by: rotationAngle)
            context.translateBy(x: -originalImage.size.width / 2.0, y: -originalImage.size.height / 2.0)

            // Draw the rotated image
            originalImage.draw(at: .zero)

            // Get the rotated image from the context
            let rotatedImage = UIGraphicsGetImageFromCurrentImageContext()

            // End the image context
            UIGraphicsEndImageContext()

            return rotatedImage
        }
        return nil
    }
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
   
    func  print_speed_minus_func(){
       
        print_speedText = speedTextField.text!
       //print(print_speedText)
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
          
         //   print("Conversion to Int failed")
        }
     
     }
     func print_speed_plus_func(){
         
         print_speedText = speedTextField.text!
       // print(print_speedText)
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
             //print("Conversion to Int failed")
         }
     }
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
        selectContrastLabel.text = "128"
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
        //print("Select Contrast Label tapped")
    }
    // Handle tap gesture on the label
    @objc func selectContrastLabelTapped() {
        // Code to be executed when the label is tapped
        pickerView.isHidden = false
               toolbar.isHidden = false
        setupPickerView()
        setupToolbarPickewr()
       // print("Select Contrast Label tapped")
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
    @objc func printButtonTapped() {
        
       
        
        if ((printerLabel.text?.hasPrefix("PL")) != nil)
       {
            
            
           // flag_true = 0
            print_steepCPCL()
            print("From CPCL")
            var   zero = "0"
            saveTextToUserDefaults(text: zero, key: "print_zero")
           
       }
        // Handle print button tap
      else   if printercategory == "esc"
        {
            if (imageWidth! / 8) > 40
            {
                if let presentedAlert = self.presentedViewController as? UIAlertController {
                            // An alert controller is currently presented
                            print("Alert controller is presented")
                            presentedAlert.dismiss(animated: true, completion: nil)
                        } else {
                            // No alert controller is currently presented
                            print("No alert controller is presented")
                        }
                SPIndicator.present(title: languageFile.get_Issue(forLanguage: languageCode!), message: languageFile.get_Issue_message(forLanguage: languageCode!), preset: .error, from: .bottom)
                
            }
            else
            {
              
                print_steep22()
            }
        }
       
        
        
    }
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
}
