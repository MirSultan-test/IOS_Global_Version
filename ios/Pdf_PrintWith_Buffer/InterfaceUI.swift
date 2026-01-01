//
//  InterfaceUI.swift
//  Runner
//
//  Created by sang on 30/4/24.
//
import Foundation
import UIKit
import CoreBluetooth
import SPIndicator
import SVProgressHUD
import DataCompression
import Network
import zlib
import AVFoundation
extension PDFBufferCompleteController {
   
    func setupScrollView() {
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        scrollView.delegate = self
        scrollView.isScrollEnabled = true
        scrollView.showsVerticalScrollIndicator = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.contentSize = view.bounds.size
        scrollView.backgroundColor = UIColor.white
    }
    func setupToolbar() {
        let toolbar = UIToolbar()
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toolbar)
        let toolbarTapGesture = UITapGestureRecognizer(target: self, action: #selector(toolbarTapped))
                toolbar.addGestureRecognizer(toolbarTapGesture)
        toolbar.backgroundColor = UIColor.white
        let leftImage = UIImage(named: "image1")
        let leftButton = UIBarButtonItem(image: leftImage, style: .plain, target: self, action: #selector(leftButtonTapped))
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let label = UILabel()
        //2025-10-13 by angnel================
        //label.text = languageFile.getPrint_preview(forLanguage: languageCode!)
        label.text = {
            let baseText = languageFile.getPrint_preview(forLanguage: languageCode!)
            return self.commandFromAPI.lowercased() == "zip" ? "\(baseText)-Z" : baseText
        }()
        //=======================
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)
        //2025-10-12 by angnel================
        //let rightImage = UIImage(named: "image")
        let rightImage = UIImage(
            named: self.isIpAddress(self.getThermalBlueToothName) ? "wifi-01" : "bluetoothimage"
        )
        //========================
        let rightButton = UIBarButtonItem(image: rightImage, style: .plain, target: self, action: #selector(rightButtonTapped))
        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace, rightButton], animated: false)
        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            toolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
            toolbar.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    func Makezero(){
        printButton.isEnabled = true
        self.is_clicked = false
        self.printCounts.removeAll()
        discoveredPeripherals.removeAll();
        bleManager?.disconnect()
        self.fromimageprint = false
        var   zero = "0"
        self.currentIndex_sending = 0
        saveTextToUserDefaults(text: zero, key: "print_zero")
    }
    @objc func toolbarTapped() {
        //2025-10-13 by angenl=================
//        clearList()
//        Makezero()
//        self.dismiss(animated: true, completion: nil)
        //==========================
        }
    @objc func leftButtonTapped() {
        clearList()
        Makezero()
        self.dismiss(animated: true, completion: nil)
    }

    @objc func rightButtonTapped() {
        //2025-10-13 by angenl=================
//       Makezero()
//        self.dismiss(animated: true, completion: nil)
        //==========================
    }
    func  clearList()
    {
        if !allpdfimages.isEmpty {
            allpdfimages.removeAll()
            if allpdfimages.isEmpty {
            } else {
            }
        } else {
        }
        //2025-10-04 by angenl========
        if let manager = self.angenlbleManager {
                manager.disconnect()
                self.angenlbleManager = nil
                print("🧹 已关闭 BLE Manager")
        }
        //================================
    }
    func addImageView() {
        scrollView.addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 300),
            imageView.heightAnchor.constraint(equalToConstant: 200),
            imageView.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            imageView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 60 + 50),
        ])
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "in"
        label.textColor = .black
        label.font = UIFont.systemFont(ofSize: 12)
        imageView.addSubview(label)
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
        checkboxView.layer.cornerRadius = 10
        checkboxView.layer.masksToBounds = true
        let leftSubview = UIView()
        leftSubview.translatesAutoresizingMaskIntoConstraints = false
        leftSubview.backgroundColor = UIColor.white
        leftSubview.layer.borderColor = UIColor.white.cgColor
        leftSubview.layer.borderWidth = 1.0
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(checkboxViewTapped))
        leftSubview.addGestureRecognizer(tapGesture)
        differLabel.translatesAutoresizingMaskIntoConstraints = false
        differLabel.textAlignment = .left
        differLabel.textColor = UIColor.black
        differLabel.text = languageFile.get_coloreffect(forLanguage: languageCode!)
        leftSubview.addSubview(differLabel)
        checkboxImageView.translatesAutoresizingMaskIntoConstraints = false
            checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
            checkboxImageView.contentMode = .scaleAspectFit
        leftSubview.addSubview(checkboxImageView)
        let rightSubview = UIView()
        rightSubview.translatesAutoresizingMaskIntoConstraints = false
        rightSubview.backgroundColor = UIColor.white
        rightSubview.layer.borderColor = UIColor.white.cgColor
        rightSubview.layer.borderWidth = 1.0
        let tapGesture1 = UITapGestureRecognizer(target: self, action: #selector(checkboxViewTapped1))
        rightSubview.addGestureRecognizer(tapGesture1)
        plusLabel.translatesAutoresizingMaskIntoConstraints = false
        plusLabel.textAlignment = .left
        plusLabel.textColor = UIColor.black
        plusLabel.text =  languageFile.get_plusPrinter(forLanguage: languageCode!)
        rightSubview.addSubview(plusLabel)
        plusImageView.translatesAutoresizingMaskIntoConstraints = false
        plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
        plusImageView.contentMode = .scaleAspectFit
        rightSubview.addSubview(plusImageView)
        checkboxView.addSubview(leftSubview)
        checkboxView.addSubview(rightSubview)
        scrollView.addSubview(checkboxView)
        if self.commandFromAPI.lowercased() == "cpcl"
        {

            rightSubview.isHidden = false
            isChecked_plus = true
            saveTextToUserDefaults(text: "1", key: "plus")
            plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")

        }
        else
        {

            rightSubview.isHidden = true
            isChecked_plus = false
            saveTextToUserDefaults(text: "0", key: "plus")
            plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")

        }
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
        plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
    }
    @objc func checkboxViewTapped1() {
        isChecked_plus.toggle()
        plusImageView.image = UIImage(named: isChecked_plus ? "approved" : "unchecked")
    }
    @objc func checkboxViewTapped() {
        isChecked.toggle()
     checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
    }
        @objc func checkboxTapped() {
            isChecked.toggle()
            checkboxImageView.image = UIImage(named: isChecked ? "approved" : "unchecked")
        }
    func addStatusView() {
        statusView.isHidden = true

        statusView.translatesAutoresizingMaskIntoConstraints = false
        statusView.backgroundColor = UIColor.white
        statusView.layer.borderColor = UIColor.gray.cgColor
        statusView.layer.borderWidth = 1.0
        statusView.layer.cornerRadius = 10
        statusView.layer.masksToBounds = true
        scrollView.addSubview(statusView)
        printerLabel.translatesAutoresizingMaskIntoConstraints = false
        printerLabel.textAlignment = .left
        printerLabel.textColor = UIColor.black
        printerLabel.text = languageFile.getPrinter(forLanguage: languageCode!)
        connectionStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        connectionStatusLabel.textAlignment = .right
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(statusViewTapped))
            statusView.addGestureRecognizer(tapGesture)
        statusView.addSubview(printerLabel)
        statusView.addSubview(connectionStatusLabel)
        updateConnectionStatus()
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateConnectionStatus), userInfo: nil, repeats: true)
        NSLayoutConstraint.activate([
            statusView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            statusView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            statusView.topAnchor.constraint(equalTo: checkboxView.bottomAnchor, constant: 10),
            statusView.heightAnchor.constraint(equalToConstant: 0 ),
            printerLabel.leadingAnchor.constraint(equalTo: statusView.leadingAnchor, constant: 10),
            printerLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            connectionStatusLabel.trailingAnchor.constraint(equalTo: statusView.trailingAnchor, constant: -10),
            connectionStatusLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
        ])
    }

//    func fetchModelNo(completion: @escaping ([String]) -> Void) {
//        guard let url = URL(string: "https://grozziieget.zjweiting.com:8033/tht/allModelInfo") else {
//            completion([])
//            return
//        }
//        var request = URLRequest(url: url)
//        request.httpMethod = "GET"
//        let session = URLSession.shared
//        let task = session.dataTask(with: request) { (data, response, error) in
//            if let error = error {
//                print("Error: \(error.localizedDescription)")
//                completion([])
//                return
//            }
//            guard let data = data else {
//                print("No data received")
//                completion([])
//                return
//            }
//            do {
//                var modelNoList: [String] = []
//                let json = try JSONSerialization.jsonObject(with: data, options: [])
//                if let models = json as? [[String: Any]] {
//                    for model in models {
//                        if let modelNo = model["modelNo"] as? String {
//                            modelNoList.append(modelNo)
//                        }
//                    }
//                }
//                completion(modelNoList)
//            } catch {
//                print("Error parsing JSON: \(error.localizedDescription)")
//                completion([])
//            }
//        }
//        task.resume()
//    }
//2024/12/27 by angenl
//    @objc func statusViewTapped() {
//        fetchModelNo { modelNoList in
//            DispatchQueue.main.async {
//
//                // 建立一个可变的临时变量
//                var finalModelNoList = modelNoList
//
//                // 1. 如果列表不为空，并且本地还没有存过数据，就存储
//                if !finalModelNoList.isEmpty {
//                    if let storedList = UserDefaults.standard.array(forKey: "ModelNoListKey") as? [String],
//                       !storedList.isEmpty {
//                        print("本地已有数据，不再存储。")
//                    } else {
//                        UserDefaults.standard.set(finalModelNoList, forKey: "ModelNoListKey")
//                    }
//                }
//                // 2. 如果为空，就试着从本地读取
//                else {
//                    if let storedList = UserDefaults.standard.array(forKey: "ModelNoListKey") as? [String],
//                       !storedList.isEmpty {
//                        // 注意这里用 finalModelNoList，而不是 modelNoList
//                        finalModelNoList = storedList
//                    } else {
//                        finalModelNoList = []
//                    }
//                }
//
//                // 跳转传参
//                let storyboard = UIStoryboard(name: "Main", bundle: nil)
//                let secondController = storyboard.instantiateViewController(withIdentifier: "esc_table") as! TableviewForEscController
//                secondController.languageCode = self.languageCode
//                secondController.allapidata = finalModelNoList
//                self.present(secondController, animated: true, completion: nil)
//            }
//        }
//    }
    func fetchModelNo(completion: @escaping ([String]) -> Void) {
        let urlString = "https://grozziieget.zjweiting.com:8033/tht/allModelInfo"//https://grozziieget.zjweiting.com:8033/tht/allWifiModelInfo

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
        fetchModelNo { modelNoList in
            DispatchQueue.main.async {
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let secondController = storyboard.instantiateViewController(withIdentifier: "esc_table") as! TableviewForEscController
                secondController.languageCode = self.languageCode
                secondController.allapidata = modelNoList
                self.present(secondController, animated: true, completion: nil)
            }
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
        printCopyLabel.textColor = UIColor.black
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
        countTextField.resignFirstResponder()
            return true
        }
    @objc func decreaseButtonTapped() {
        print_copy_minus_func()
    }

    @objc func increaseButtonTapped() {
        print_copy_plus_func()
    }
    func print_copy_plus_func(){
        labelText = countTextField.text!
        if let intValue2 = Int(labelText) {
            if(intValue2 >= 100){
            }
            else
            {
                let  minus: Int = intValue2 + 1
                countTextField.text = String(minus)
            }
        } else {
        }

    }
    func print_copy_minus_func(){
        labelText = countTextField.text!
        if let intValue = Int(labelText) {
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
        printDensityLabel.textColor = UIColor.black
        printDensityLabel.widthAnchor.constraint(equalToConstant: 100).isActive = true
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
        valueLabel.textColor = UIColor.black
        valueLabel.textAlignment = .center
        densityView.addSubview(printDensityLabel)
        densityView.addSubview(densitySlider)
        densityView.addSubview(valueLabel)
        NSLayoutConstraint.activate([
            densityView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            densityView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            densityView.topAnchor.constraint(equalTo: additionalView.bottomAnchor, constant: 10),
            densityView.heightAnchor.constraint(equalToConstant: 50),
            printDensityLabel.leadingAnchor.constraint(equalTo: densityView.leadingAnchor, constant: 10),
            printDensityLabel.centerYAnchor.constraint(equalTo: densityView.centerYAnchor),
            densitySlider.leadingAnchor.constraint(equalTo: printDensityLabel.trailingAnchor, constant: 40),
            densitySlider.widthAnchor.constraint(equalToConstant: 100),
            densitySlider.centerYAnchor.constraint(equalTo: densityView.centerYAnchor),
            densitySlider.heightAnchor.constraint(equalToConstant: 40),
            valueLabel.trailingAnchor.constraint(equalTo: densityView.trailingAnchor, constant: -10),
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
                  updateIndexLabel()
              }
          }
      }
      @objc func imageViewTapped() {
          advanceImage()
      }
      func advanceImage() {
          currentIndex += 1
          if currentIndex >= allpdfimages.count {
              currentIndex = 0
          }
          updateIndexLabel()
          showImage()
      }
    func updateIndexLabel() {
        let totalImages = allpdfimages.count
        let currentIndexToShow = currentIndex + 1
        label.text = "\(currentIndexToShow)/\(totalImages)"
    }
    func convertDataToRotatedImage(_ data: Data) -> UIImage? {
        if let originalImage = UIImage(data: data) {
            let rotationAngle: CGFloat = CGFloat(rotationDegree!) * .pi / 180.0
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
        printSpeedLabel.textColor = UIColor.black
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
        NSLayoutConstraint.activate([
            printSpeedView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            printSpeedView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            printSpeedView.topAnchor.constraint(equalTo: densityView.bottomAnchor, constant: 10),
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
        print_speed_plus_func()
    }

    func  print_speed_minus_func(){
        print_speedText = speedTextField.text!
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
        }

     }
     func print_speed_plus_func(){
         print_speedText = speedTextField.text!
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
        let tapGesture2 = UITapGestureRecognizer(target: self, action: #selector(selectContrastLabelTapped_view))
        contrastView.isUserInteractionEnabled = true
        contrastView.addGestureRecognizer(tapGesture2)
        let contrastLabel = UILabel()
        contrastLabel.textColor = UIColor.black
        contrastLabel.translatesAutoresizingMaskIntoConstraints = false
        contrastLabel.text = languageFile.getConstract(forLanguage: languageCode!)
        contrastLabel.textAlignment = .left
        selectContrastLabel.translatesAutoresizingMaskIntoConstraints = false
        selectContrastLabel.text = "180"
        selectContrastLabel.textColor = UIColor.black
        selectContrastLabel.textAlignment = .right
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(selectContrastLabelTapped))
        selectContrastLabel.isUserInteractionEnabled = true
        selectContrastLabel.addGestureRecognizer(tapGesture)
        contrastView.addSubview(contrastLabel)
        contrastView.addSubview(selectContrastLabel)
        NSLayoutConstraint.activate([
            contrastView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            contrastView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            contrastView.topAnchor.constraint(equalTo: printSpeedView.bottomAnchor, constant: 10),
            contrastView.heightAnchor.constraint(equalToConstant: 50),
            contrastLabel.leadingAnchor.constraint(equalTo: contrastView.leadingAnchor, constant: 10),
            contrastLabel.centerYAnchor.constraint(equalTo: contrastView.centerYAnchor),
            selectContrastLabel.trailingAnchor.constraint(equalTo: contrastView.trailingAnchor, constant: -10),
            selectContrastLabel.centerYAnchor.constraint(equalTo: contrastView.centerYAnchor),
        ])
    }
    @objc func selectContrastLabelTapped_view() {
        pickerView.isHidden = false
               toolbar.isHidden = false
        setupPickerView()
        setupToolbarPickewr()
    }
    @objc func selectContrastLabelTapped() {
        pickerView.isHidden = false
               toolbar.isHidden = false
        setupPickerView()
        setupToolbarPickewr()
    }
    func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
        let attributedString = NSAttributedString(string: listofconstract[row], attributes: [NSAttributedString.Key.foregroundColor: UIColor.black])
        return attributedString
    }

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
        if let defaultIndex = listofconstract.firstIndex(of: listofconstract[row]) {
                    pickerView.selectRow(defaultIndex, inComponent: 0, animated: false)
                }
        }
    func addPrintButton() {
        let buttonColor = UIColor(hex: hexColor)

        printButton.translatesAutoresizingMaskIntoConstraints = false
        printButton.setTitle("\(languageFile.getPrint(forLanguage: languageCode!))", for: .normal)
        printButton.backgroundColor = buttonColor
        printButton.setTitleColor(UIColor.white, for: .normal)
        printButton.layer.cornerRadius = 10.0
        printButton.addTarget(self, action: #selector(printButtonTapped), for: .touchUpInside)
        scrollView.addSubview(printButton)
        NSLayoutConstraint.activate([
            printButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            printButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            printButton.topAnchor.constraint(equalTo: contrastView.bottomAnchor, constant: 10),
            printButton.heightAnchor.constraint(equalToConstant: 50),
            printButton.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -500),
        ])
    }
    //
    func afterAPImatch()
    {
        if (self.commandFromAPI.lowercased() == "cpcl")
       {
            print_steepCPCL()
            var   zero = "0"
            saveTextToUserDefaults(text: zero, key: "print_zero")
       }
      else   if (self.commandFromAPI.lowercased() == "esc")
        {
            saveTextToUserDefaults(text: "0", key: "plus")
            if (imageWidth! / 8) > 48
            {
                //SPIndicator.present(title: languageFile.get_Issue(forLanguage: languageCode!), message: languageFile.get_Issue_message(forLanguage: languageCode!), preset: .error, from: .bottom)

                showToast(message: languageFile.get_Issue_message(forLanguage: languageCode!), fontSize: 14)
                printButton.isEnabled = true
                self.is_clicked == false


            }
            else
            {
                print("esc_come_11111");
                print_steep22()
            }
        }
    }
//    func presentFixedFontToast(title: String, message: String?) {
//        let view = SPIndicatorView(title: title, message: message, preset: .error)
//        view.presentSide = .bottom
//
//        // 设置固定字体，不随系统变化
//        if let titleLabel = view.value(forKey: "titleLabel") as? UILabel {
//            titleLabel.font = UIFont.systemFont(ofSize: 16)
//            titleLabel.adjustsFontForContentSizeCategory = false
//        }
//
//        if let messageLabel = view.value(forKey: "messageLabel") as? UILabel {
//            messageLabel.font = UIFont.systemFont(ofSize: 14)
//            messageLabel.adjustsFontForContentSizeCategory = false
//        }
//
//        view.present()
//    }
    func showToast(
            message: String,
            duration: TimeInterval = 2.0,
            fontSize: CGFloat = 14.0
        ) {
            let toastLabel = UILabel()
            toastLabel.text = message
            toastLabel.textColor = .white
            toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
            toastLabel.textAlignment = .center
            toastLabel.font = UIFont.systemFont(ofSize: fontSize) // 固定字体大小
            toastLabel.adjustsFontForContentSizeCategory = false // 禁止跟随系统字体
            toastLabel.numberOfLines = 0
            toastLabel.layer.cornerRadius = 10
            toastLabel.clipsToBounds = true

            let maxWidth = view.frame.size.width - 40
            let textSize = toastLabel.sizeThatFits(CGSize(width: maxWidth, height: .greatestFiniteMagnitude))
            toastLabel.frame = CGRect(
                x: 20,
                y: view.frame.size.height - textSize.height - 100,
                width: maxWidth,
                height: textSize.height + 20
            )

            view.addSubview(toastLabel)
            toastLabel.alpha = 0

            UIView.animate(withDuration: 0.3, animations: {
                toastLabel.alpha = 1.0
            }) { _ in
                UIView.animate(withDuration: 0.3, delay: duration, options: .curveEaseOut, animations: {
                    toastLabel.alpha = 0.0
                }) { _ in
                    toastLabel.removeFromSuperview()
                }
            }
        }
    func showAlertWithTitleAndMessage(title: String, message: String) {
            DispatchQueue.main.async {
                let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
                let okAction = UIAlertAction(title: self.languageFile.getConfirmation_ok(forLanguage: self.languageCode!), style: .default, handler: { action in
                    switch action.style{
                        case .default:

                        self.clearList()

                        self.Makezero()
                        self.dismiss(animated: true, completion: nil)
                    case .cancel: break
                    case .destructive: break

                    }
                })
                alertController.addAction(okAction)
                self.present(alertController, animated: true, completion: nil)
            }
        }
    func show()
    {
        let alertTitle = self.languageFile.getWarningTitle(forLanguage: self.languageCode!)
                let alertMessage = self.languageFile.getWarningMessage(forLanguage: self.languageCode!)
                showAlertWithTitleAndMessage(title: alertTitle, message: alertMessage)
    }
    //
    @objc func printButtonTapped() {
       print("JJJJJJJJJJJJBNnbn")
        print(self.commandFromAPI)
        print(self.getThermalBlueToothName)
        //self.commandFromAPI = "zip"
        //self.getThermalBlueToothName = "PL-TP870 SZ-3B52(BLE)"
     /*

         if self.is_clicked == false {
                    printButton.isEnabled = false
                    self.is_clicked == true
                    let operationQueue = OperationQueue()
                    let backgroundOperation = BlockOperation { [self] in

                        self.goto_print_cpcl = 0
                        self.printCounts.removeAll()
                        self.compressedDataArrayforPrint.removeAll()
                        self.currentIndex_sending = 0
                        DispatchQueue.main.async {
                            self.startPrintingNotification(message: self.languageFile.getPrinterConnect(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!))
                            self.onclicktask()
                        }
                    }

                    operationQueue.addOperation(backgroundOperation)

                }
                else {

                }
      */
//===2025-10-02 by angenl===================================
        
        if self.commandFromAPI.lowercased() == "zip"
        {
            
            DispatchQueue.main.async {
                
                if(self.isIpAddress(self.getThermalBlueToothName))
                {
                    self.isConnectZIPWifi()
                }
                else
                {
                    self.isConnectZIPBLE()
                }
                
            }
        }
        else{
                    if InternetConnectionManager.isConnectedToNetwork(){
                        print("ArifulConnected")
                        if self.is_clicked == false {
                                   printButton.isEnabled = false
                                   self.is_clicked == true
                                   let operationQueue = OperationQueue()
                                   let backgroundOperation = BlockOperation { [self] in
            
                                       self.goto_print_cpcl = 0
                                       self.printCounts.removeAll()
                                       self.compressedDataArrayforPrint.removeAll()
                                       self.currentIndex_sending = 0
                                       DispatchQueue.main.async {
                                           self.startPrintingNotification(message: self.languageFile.getPrinterConnect(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!))
                                           self.onclicktask()
                                       }
                                   }
            
                                   operationQueue.addOperation(backgroundOperation)
            
                               }
                               else {
            
                               }
                    }else{
                        print("ArifulNot")
                        if self.is_clicked == false {
                                   printButton.isEnabled = false
                                   self.is_clicked == true
                                   let operationQueue = OperationQueue()
                                   let backgroundOperation = BlockOperation { [self] in
            
                                       self.goto_print_cpcl = 0
                                       self.printCounts.removeAll()
                                       self.compressedDataArrayforPrint.removeAll()
                                       self.currentIndex_sending = 0
                                       DispatchQueue.main.async {
                                           self.startPrintingNotification(message: self.languageFile.getPrinterConnect(forLanguage: self.languageCode!), title: self.languageFile.getPrintStatus(forLanguage: self.languageCode!))
                                           //self.withoutinternet()
                                           self.onclicktask()
                                       }
                                   }
            
                                   operationQueue.addOperation(backgroundOperation)
            
                               }
                               else {
            
                               }
                    }
            
        }
        
        
 


//======================================================

    }
    func onclicktask()
    {

                print("Internet is available")
                self.withinternet()




    }
    //2025-07-26 by angenl========================

    func withoutinternet(){
        DispatchQueue.main.async {
            self.afterAPImatch()
        }
//        print("HHJJHJHJHJHJHJH")
//        DispatchQueue.main.async {
//            var name_get: String =  self.printerLabel.text!
//            if (name_get == "Printer" || name_get == "Pencetak"  || name_get == "Mesin pencetak"  || name_get == "Máy in" || name_get == "Printer"  || name_get == "เครื่องพิมพ์" || name_get == "打印机" )
//            {
//                DispatchQueue.main.async {
//
//                    SPIndicator.present(title: "\(self.languageFile.getPrint_Failed(forLanguage: self.languageCode!))", message: "\(self.languageFile.getPrint_Failed_message_2(forLanguage: self.languageCode!))", preset: .error, from: .bottom)
//                }
//            }
//            else {//4
//                print("ggggggggg")
//                DispatchQueue.main.async {//3
//                    if   name_get.contains("BLE") {//2
//                        name_get = name_get.replacingOccurrences(of: "(BLE)", with: "")
//                        let newName = ""+name_get
//                        if let lastIndex = newName.lastIndex(of: "-") {//1
//                            let modifiedName = String(newName.prefix(upTo: lastIndex))
//                            print("modifiedName \(modifiedName)")
//                            let foundItem = self.manager.searchByBLEName("\(name_get)")
//                            if let maxHight = foundItem.maxHeight as? Int {
//                                self.heightFromAPI = maxHight
//                            }
//                            if var maxWidth = foundItem.maxWidth as? Int {
//                                self.widthFromAPI = maxWidth
//                            }
//                            if var command = foundItem.command as? String {
//                                self.commandFromAPI = command
//                            }
//                            if var sliderImageMark  = foundItem.sliderImageMark as? String {
//                            }
//                            if self.heightFromAPI == 9999{
//                                print("kkkkiiiiiii")
//                                DispatchQueue.main.async {
//
//                                    SPIndicator.present(title: "\(self.languageFile.WarningtoTurnOn(forLanguage: self.languageCode!))", message: "\(self.languageFile.WarningtoTurnOn(forLanguage: self.languageCode!))", preset: .error, from: .bottom)
//                                }
//                            }
//                            else{
//                                DispatchQueue.main.async {
//                                    var widthcheck = self.imageWidth! / 8
//                                    var heightCheck = self.imageHeight! / 8
//                                    if  widthcheck > self.widthFromAPI || heightCheck > self.heightFromAPI
//                                    {
//                                        DispatchQueue.main.async {
//                                            self.show()
//                                        }
//                                    }
//                                    else{
//                                        DispatchQueue.main.async {
//                                            self.afterAPImatch()
//                                        }
//                                    }
//                                }
//                            }
//                        }//1
//                    }//2
//                }//3
//
//            }//4
//        }
    }
    func withinternet(){
        DispatchQueue.main.async {
            self.afterAPImatch()
        }
//        DispatchQueue.main.async {//6
//            var name_get: String =  self.printerLabel.text!
//            if (name_get == "Printer" || name_get == "Pencetak"  || name_get == "Mesin pencetak"  || name_get == "Máy in" || name_get == "Printer"  || name_get == "เครื่องพิมพ์" || name_get == "打印机" )
//            {
//                DispatchQueue.main.async {
//
//                    SPIndicator.present(title: "\(self.languageFile.getPrint_Failed(forLanguage: self.languageCode!))", message: "\(self.languageFile.getPrint_Failed_message_2(forLanguage: self.languageCode!))", preset: .error, from: .bottom)
//                }
//            }
//            else {//5
//                if   name_get.contains("BLE") {//4
//                    name_get = name_get.replacingOccurrences(of: "(BLE)", with: "")
//                    let newName = ""+name_get
//                    if let lastIndex = newName.lastIndex(of: "-") {//3
//                        let modifiedName = String(newName.prefix(upTo: lastIndex))
//                        self.fetchModelInfo(blue_name: "\(modifiedName)") { modelInfo in//2
//                            if let modelInfo = modelInfo {//1
//                                if let maxHight = modelInfo["maxHight"] as? Int {
//                                    self.heightFromAPI = maxHight
//                                }
//                                if var maxWidth = modelInfo["maxWidth"] as? Int {
//                                    self.widthFromAPI = maxWidth
//                                }
//                                if var command = modelInfo["command"] as? String {
//                                    self.commandFromAPI = command
//                                }
//                                if var sliderImageMark  = modelInfo["sliderImageMark"] as? String {
//                                    let timestamp = Int(Date().timeIntervalSince1970)
//                                    var timeString = String(timestamp)
//                                    timeString = String(timeString.prefix(4))
//                                    var updateList: [CompanyProductModel] = []
//                                    let listOperation = ListOperation( preferencesName: "ModelInformation", key: "userdetailsKey")
//                                    let companyProductModel = CompanyProductModel(printerName: ""+sliderImageMark, flag: ""+sliderImageMark, time: timeString)
//                                    updateList.append(companyProductModel)
//                                    var previousList = listOperation.getPreviousDataFromList() ?? []
//                                    if previousList.isEmpty {
//                                        let updatedList = listOperation.updateList(previousList: updateList, newList: updateList)
//                                    }
//                                    else{
//                                        let updatedList = listOperation.updateList(previousList: previousList, newList: updateList)
//                                    }
//                                }
//                                //
//                                if var sliderImageMazzzrk  = modelInfo["sliderImageMark"] as? String {
//                                    let manager = StoredInLocalDatabaseListManager()
//                                    let newData = StoredInLocalDatabaseModel(
//                                        BLE_name: "\(name_get)",
//                                        maxHeight:  self.heightFromAPI,
//                                        maxWidth: self.widthFromAPI,
//                                        command: "\(self.commandFromAPI)",
//                                        sliderImageMark: "\(sliderImageMazzzrk)"
//                                    )
//                                    manager.addData(newData)
//                                    let updatedList = manager.getPreviousDataList()
//                                }
//                                //
//                                var widthcheck = self.imageWidth! / 8
//                                var heightCheck = self.imageHeight! / 8
//                                if  widthcheck > self.widthFromAPI || heightCheck > self.heightFromAPI
//                                {
//                                    DispatchQueue.main.async {
//                                        self.show()
//                                    }
//                                }
//                                else{
//                                    DispatchQueue.main.async {
//                                        self.afterAPImatch()
//                                    }
//                                }
//                            }//1
//                            else {
//                                DispatchQueue.main.async {
//
//                                    SPIndicator.present(title: "\(self.languageFile.getPrint_Failed(forLanguage: self.languageCode!))", message: "\(self.languageFile.getPrint_Failed_message_2(forLanguage: self.languageCode!))", preset: .error, from: .bottom)
//                                }
//                            }
//                        }//2
//                    }//3
//                }//4
//            }//5
//        }//6
    }
    //==========================================================
    func setupPickerView() {
        pickerView.backgroundColor = .white
        pickerView.dataSource = self
        pickerView.delegate = self
        view.addSubview(pickerView)
        pickerView.translatesAutoresizingMaskIntoConstraints = false
        pickerView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        pickerView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        pickerView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        pickerView.heightAnchor.constraint(equalToConstant: 200).isActive = true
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
                    selectContrastLabel.text = selectedOption
                }
        pickerView.isHidden = true
               toolbar.isHidden = true
    }
    //2025-10-02 by angenl ble============
    
    func isConnectZIPBLE()
    {
        print("bbbbbb")
        self.showAngenlLoadingAlert()
        if let manager = self.angenlbleManager {
                if manager.isReadyToConnect {//isReadyToSend
                    self.sendAllPDFData()
                } else {
                    
                    manager.startScanAndConnect()  // 👉 这里重新扫描连接
                }
                
            } else {
                // ✅ 第一次点击才会创建 manager
                self.angenlbleManager = AngenlBLEManagerWithRT(targetName: getThermalBlueToothName)
                self.BLEconnectAndSend()
               
            }
        
    }
    func sendAllPDFData(){
        
        let totalPrintCommands = Int(self.countTextField.text!) ?? 1

        for image in self.allpdfimages{
            let resizedBitmap = self.addBitmapTo864Width(self.convertDataToImage(image))
            //let pageData = self.getAngenlSendDateUSBtoZipOnePageAndCompress(img: resizedBitmap!, printSpeed: 1, printDensity: 1)
            let pageData = self.getAngenlSendDateUSBtoZipNoSpliteAndCompress(img: resizedBitmap!, printSpeed: 1, printDensity: 1)
            let dataToSend = Data(pageData)
            print("dataToSend")
            print(dataToSend.count)
            for _ in 0..<totalPrintCommands {
                self.angenlbleManager!.send(data: dataToSend)//self.angenlbleManager!.sendData(dataToSend) // 发送给同一个 BLEManager
            }
        }
    }
    func BLEconnectAndSend()
    {
        self.angenlbleManager!.onReadyToSendR = {//onReadyToSend
            self.sendAllPDFData()
        }
        self.angenlbleManager!.onDisconnected = {
            print("111")
            self.dismissAngenlLoadingAlert()
            self.angenlbleManager!.disconnect()
            
            
        }
        self.angenlbleManager!.onFailed = {error in
            print("222")
            self.dismissAngenlLoadingAlert()
            self.angenlbleManager!.disconnect()
            
        }
        self.angenlbleManager!.onAllDataSent = {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    print("333")
                    self.dismissAngenlLoadingAlert()
                    self.angenlbleManager!.disconnect()
                    
                }
        }
    }

    //===================================
    //2025-10-01 by angenl wifi=========
    func isIpAddress(_ ipAddress: String?) -> Bool {
        guard let ip = ipAddress?.trimmingCharacters(in: .whitespacesAndNewlines),
              !ip.isEmpty else {
            return false
        }

        // IPv4 匹配正则（0–255）
        let regex = #"^(25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d{2}|[1-9]?\d)){3}$"#
        return ip.range(of: regex, options: .regularExpression) != nil
    }
    func isConnectZIPWifi(){
        print("getThermalBlueToothName")
        print(self.getThermalBlueToothName)
        self.showAngenlLoadingAlert()
        self.stopSilence()
        self.endBack()
        self.beginTask()
        self.playSilence()//houtai yunxing
        
        guard let client = self.client else {
                // client 不存在，先初始化再连接
                self.client = SimpleTCPClient()
                self.connectAndSend()
                return
            }

        if client.isConnected {
                // 已经连接，直接发送
                self.ZlibPrintByangenl()
            } else {
                // 未连接，重新发起连接
                self.connectAndSend()
            }
    }
    func connectAndSend() {
        print("angenl_connect wifi!!!")
        print("client: \(client)")
            client?.onConnected = {
                print("连接成功，可以发数据了")
                //let message = "Hello Printer"
                //client.send(message.data(using: .utf8)!)
                self.ZlibPrintByangenl()
            }
            
            client?.onFailed = { error in
                print("连接失败: \(error?.localizedDescription ?? "未知错误")")
                self.stopSilence()
                self.dismissAngenlLoadingAlert()
                self.client!.disconnect()
            }
            
            client?.onTimeout = {
                print("连接超时")
                self.stopSilence()
                self.dismissAngenlLoadingAlert()
                self.client!.disconnect()
            }
            
            client?.onDisconnected = {
                print("连接断开")
                self.stopSilence()
                self.dismissAngenlLoadingAlert()
                self.client!.disconnect()
            }
            
        client?.connect(to: self.getThermalBlueToothName, port: 9100, timeout: 3)//elf.getThermalBlueToothName
        }
//    func ZlibPrintByangenl(){
//        for currentIndex in 0..<allpdfimages.count {
//            if allpdfimages.indices.contains(currentIndex) {
//                let resizedBitmap = addBitmapTo864Width( allpdfimages[currentIndex])
//                let getZipONePageData = getAngenlSendDateUSBtoZipOnePageAndCompress(resizedBitmap,1,1)
//                let dataToSend = Data(getZipONePageData)
//                for i in 0..<totalPrintCommands{
//                    client.send(dataToSend)
//                }
//
//            }
//        }
//    }

    
    
    func stopSilence(){
        AngenlmPlayer?.stop()
       }
    func playSilence() {
          guard let url = Bundle.main.url(forResource: "aha", withExtension: "mp3") else { return }
          do {
              AngenlmPlayer = try AVAudioPlayer(contentsOf: url)
              AngenlmPlayer?.numberOfLoops = -1 // 无限循环
              //
              if self.Angenlmusiccode == "0"
              {
                  AngenlmPlayer?.volume = 0.0//bo fang yin yue wu sheng
              }
              else
              {
                  AngenlmPlayer?.volume = 1//bo fang yin yue  you sheng
              }
              AngenlmPlayer?.play()
          } catch {
              print("Error creating AVAudioPlayer: \(error)")
          }
    }
    func beginTask() {
          print("begin=============")
          AngenlbackIden = UIApplication.shared.beginBackgroundTask {
              print("将要挂起=============")
              self.endBack()
          }
      }
      func endBack() {
          print("end=============")
          UIApplication.shared.endBackgroundTask(AngenlbackIden)
          self.AngenlbackIden = .invalid
      }
    
    func ZlibPrintByangenl() {
        sendPage(at: 0)
    }

    private func sendPage(at pageIndex: Int) {
        guard allpdfimages.indices.contains(pageIndex) else {
            print("🎉 所有页面发送完成")
            print("hhhhhhhhhh")
            self.dismissAngenlLoadingAlert()
            self.client!.disconnect()
            return
        }
        let totalPrintCommands = Int(self.countTextField.text!) ?? 1
        if let image = convertDataToImage(allpdfimages[pageIndex]) {
            let resizedBitmap = addBitmapTo864Width(image)!
            let pageData = getAngenlSendDateUSBtoZipOnePageAndCompress(img: resizedBitmap, printSpeed: 1, printDensity: 1)
            // 继续发送 pageData
            //let totalPrintCommands = 1
            
            sendPageRepeatedly(data: Data(pageData), times: totalPrintCommands, currentTime: 0) {
                // 当前页所有重复发送完成后，发下一页
                self.sendPage(at: pageIndex + 1)
            }
            
        } else {
            self.dismissAngenlLoadingAlert()
            print("❌ 转图片失败")
        }

        
    }

    private func sendPageRepeatedly(data: Data, times: Int, currentTime: Int, completion: @escaping () -> Void) {
        guard currentTime < times else {
            completion()
            return
        }
        
        client?.send(data) { error in
            if let error = error {
                print("❌ 第 \(currentTime + 1)/\(times) 次发送失败: \(error)")
                completion()
                return
            }
            print("📤 第 \(currentTime + 1)/\(times) 次发送完成")
            self.sendPageRepeatedly(data: data, times: times, currentTime: currentTime + 1, completion: completion)
        }
    }

    func convertDataToImage(_ data: Data) -> UIImage? {
        return UIImage(data: data)
    }

    
    func addBitmapTo864Width(_ src: UIImage?) -> UIImage? {
        let targetWidth: CGFloat = 864
        guard let src = src else { return UIImage() }

        let w = src.size.width
        let h = src.size.height

        // 已经够宽，直接返回原图
        if w >= targetWidth {
            return src
        }

        let diff = targetWidth - w
        let leftPadding = diff / 2
        let rightPadding = diff - leftPadding // 奇数处理

        // 创建画布
        let size = CGSize(width: targetWidth, height: h)
        UIGraphicsBeginImageContextWithOptions(size, true, src.scale)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }

        // 填充白色背景
        context.setFillColor(UIColor.white.cgColor)
        context.fill(CGRect(origin: .zero, size: size))

        // 绘制原图到新的画布
        src.draw(at: CGPoint(x: leftPadding, y: 0))

        // 获取新图
        let result = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return result ?? UIImage()
    }
    func spliteZLibData(_ data: Data) -> Data? {
        let compressed = compressData(data)!
        let AddZlibCommandData = angenl_zip_command(compressed)
        return AddZlibCommandData
    }
    func compressData(_ data: Data) -> Data? {
        var stream = z_stream()
        
        data.withUnsafeBytes { (rawBufferPointer: UnsafeRawBufferPointer) in
            stream.next_in = UnsafeMutablePointer<Bytef>(mutating: rawBufferPointer.bindMemory(to: Bytef.self).baseAddress!)
            stream.avail_in = uint(data.count)
        }

        let chunkSize = 1024
        var compressedData = Data()

        if deflateInit2_(&stream, Z_BEST_COMPRESSION, Z_DEFLATED, -12, 8, Z_DEFAULT_STRATEGY, ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size)) != Z_OK {
            return nil
        }

        var finished = false
        while !finished {
            var outBuffer = [UInt8](repeating: 0, count: chunkSize)
            var bytesWritten = 0

            outBuffer.withUnsafeMutableBytes { (outBufferPointer: UnsafeMutableRawBufferPointer) in
                stream.next_out = outBufferPointer.bindMemory(to: Bytef.self).baseAddress
                stream.avail_out = uint(chunkSize)
                let status = deflate(&stream, Z_FINISH)
                bytesWritten = chunkSize - Int(stream.avail_out)
                if status == Z_STREAM_END {
                    finished = true
                }
            }

            // 在闭包外再访问 outBuffer，安全
            compressedData.append(contentsOf: outBuffer[0..<bytesWritten])
        }

        deflateEnd(&stream)
        return compressedData
    }


    func angenl_zip_command(_ compressedDataY: Data) -> Data {
        let outputStreamSizeInBytesx = compressedDataY.count
        let highByte = UInt8((outputStreamSizeInBytesx >> 8) & 0xFF)
        let lowByte = UInt8(outputStreamSizeInBytesx & 0xFF)
        
        var xxY = 0
        let xxZ = 8
        
        // 创建目标数组
        var compressedDataX = [UInt8](repeating: 0, count: outputStreamSizeInBytesx + xxZ + 128)
        
        // 前 128 个字节填充 0x00
        for _ in 0..<128 {
            compressedDataX[xxY] = 0x00
            xxY += 1
        }
        
        // 写入 "ANGENL"
        let header: [UInt8] = [0x41, 0x4E, 0x47, 0x45, 0x4E, 0x4C] // 'ANGENL'
        for byte in header {
            compressedDataX[xxY] = byte
            xxY += 1
        }
        
        // 写入数据长度（高位、低位）
        compressedDataX[xxY] = highByte; xxY += 1
        compressedDataX[xxY] = lowByte; xxY += 1
        
        // 写入实际压缩数据
        compressedDataY.withUnsafeBytes { buffer in
            for byte in buffer {
                compressedDataX[xxY] = byte
                xxY += 1
            }
        }
        
        return Data(compressedDataX)
    }

//    func angenl_zip_command(_ compressedDataY: [UInt8]) -> [UInt8] {
//        let outputStreamSizeInBytesx = compressedDataY.count
//        let highByte = UInt8((outputStreamSizeInBytesx >> 8) & 0xFF)
//        let lowByte = UInt8(outputStreamSizeInBytesx & 0xFF)
//        
//        var xxY = 0
//        let xxZ = 8
//        
//        // 创建目标数组（compressedDataY.length + 8 + 128）
//        var compressedDataX = [UInt8](repeating: 0, count: outputStreamSizeInBytesx + xxZ + 128)
//        
//        // 前 128 个字节填充 0x00
//        for _ in 0..<128 {
//            compressedDataX[xxY] = 0x00
//            xxY += 1
//        }
//        
//        // 写入 "ANGENL"
//        compressedDataX[xxY] = 0x41; xxY += 1   // 'A'
//        compressedDataX[xxY] = 0x4E; xxY += 1   // 'N'
//        compressedDataX[xxY] = 0x47; xxY += 1   // 'G'
//        compressedDataX[xxY] = 0x45; xxY += 1   // 'E'
//        compressedDataX[xxY] = 0x4E; xxY += 1   // 'N'
//        compressedDataX[xxY] = 0x4C; xxY += 1   // 'L'
//        
//        // 写入数据长度（高位、低位）
//        compressedDataX[xxY] = highByte; xxY += 1
//        compressedDataX[xxY] = lowByte; xxY += 1
//        
//        // 写入实际压缩数据
//        for byte in compressedDataY {
//            compressedDataX[xxY] = byte
//            xxY += 1
//        }
//        
//        return compressedDataX
//    }
    func getAngenlSendDateUSBtoZipOnePageAndCompress(img: UIImage, printSpeed: Int, printDensity: Int) -> [UInt8] {
        guard let cgImage = img.cgImage else { return [] }
        
        var width = cgImage.width
        var height = cgImage.height
        
        if width > 864 { width = 864 }
        if height > 1080 { height = 1080 }
        
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        let bitsPerComponent = 8
        let alpha = UInt32(0xFF << 24)
        
        var pixels = [UInt32](repeating: 0, count: width * height)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let context = CGContext(data: &pixels,
                                width: width,
                                height: height,
                                bitsPerComponent: bitsPerComponent,
                                bytesPerRow: bytesPerRow,
                                space: colorSpace,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        var grayArray: [UInt8] = []
        let baos = NSMutableData()
        let compressLine = 100
        
        // 前面写入固定指令
        func appendBytes(_ values: [UInt8]) {
            grayArray.append(contentsOf: values)
        }
        
        // 写入开头的一堆初始化命令
        appendBytes([0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00])
        appendBytes([0x40,0x53,0x4D,0x53,0x03,0x84,0x0D,0x0A]) // speed
        appendBytes([0x40,0x53,0x7E,0x7E,0x4A]) // density
        appendBytes([0x40,0x53,0x47,0x53,0x02,0x0D,0x0A])
        appendBytes([0x40,0x53,0x54,0x50,0x5A,0x0A,0x14,0x14,0x14,0x14,0x14,0x14,0x5A,0x64,0x50,0x50,0x50,0x50,0x50,0x50,0x0D,0x0A])
        appendBytes([0x40,0x53,0x50,0x50,0x00])
        appendBytes([0x40,0x3C,0x00,0x00,0x00,0x00,0x00,0x00])
        
        // 遍历每一行像素
        for i in 0..<height {
            appendBytes([0x23,0x3C])
            
            var prev = -1
            var count = 0
            
            for j in 0..<width {
                let pixel = pixels[width * i + j]
                let r = Int((pixel >> 16) & 0xFF)
                let g = Int((pixel >> 8) & 0xFF)
                let b = Int(pixel & 0xFF)
                
                var grey = Int(Double(r) * 0.3 + Double(g) * 0.59 + Double(b) * 0.11)
                let mathFlag = grey > 140 ? 0 : 1
                
                // RLE 压缩逻辑
                if prev == -1 {
                    prev = mathFlag
                    count = 1
                } else if mathFlag == prev {
                    count += 1
                    if count == 256 {
                        if count == 1 {
                            appendBytes([prev == 0 ? 0x00 : 0x02])
                        } else {
                            appendBytes([prev == 0 ? 0x80 : 0x81, 0xFF])
                        }
                        count = 0
                    }
                } else {
                    if count == 1 {
                        appendBytes([prev == 0 ? 0x00 : 0x02])
                    } else if count > 1 {
                        appendBytes([prev == 0 ? 0x80 : 0x81, UInt8((count - 1) & 0xFF)])
                    }
                    prev = mathFlag
                    count = 1
                }
                
                grey = (Int(alpha) | (grey << 16) | (grey << 8) | grey)
                pixels[width * i + j] = UInt32(grey)
            }
            
            // 行结束，补尾
            if count == 1 {
                appendBytes([prev == 0 ? 0x00 : 0x02])
            } else if count > 1 {
                appendBytes([prev == 0 ? 0x80 : 0x81, UInt8((count - 1) & 0xFF)])
            }
            
            appendBytes([0x23,0x3E])
            
            if i == height - 1 {
                appendBytes([0x40,0x3E,0x0D,0x0A])
                appendBytes([0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00])
            }
            
            if (i + 1) % compressLine == 0 {
                let completePart = Data(grayArray)
                if let compressed = spliteZLibData(completePart) {
                    baos.append(compressed)
                }
                grayArray.removeAll()
            }
        }
        
        if !grayArray.isEmpty {
            let completePart = Data(grayArray)
            if let compressed = spliteZLibData(completePart) {
                baos.append(compressed)
            }
            grayArray.removeAll()
        }
        
        return [UInt8](baos as Data)
    }
    func getAngenlSendDateUSBtoZipNoSpliteAndCompress(img: UIImage, printSpeed: Int, printDensity: Int) -> [UInt8] {
        guard let cgImage = img.cgImage else { return [] }
        
        var width = cgImage.width
        var height = cgImage.height
        
        if width > 864 { width = 864 }
        if height > 1080 { height = 1080 }
        
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        let bitsPerComponent = 8
        let alpha = UInt32(0xFF << 24)
        
        var pixels = [UInt32](repeating: 0, count: width * height)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let context = CGContext(data: &pixels,
                                width: width,
                                height: height,
                                bitsPerComponent: bitsPerComponent,
                                bytesPerRow: bytesPerRow,
                                space: colorSpace,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        var grayArray: [UInt8] = []
        let baos = NSMutableData()
        let compressLine = 100
        
        // 前面写入固定指令
        func appendBytes(_ values: [UInt8]) {
            grayArray.append(contentsOf: values)
        }
        
        // 写入开头的一堆初始化命令
        appendBytes([0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00])
        appendBytes([0x40,0x53,0x4D,0x53,0x03,0x84,0x0D,0x0A]) // speed
        appendBytes([0x40,0x53,0x7E,0x7E,0x4A]) // density
        appendBytes([0x40,0x53,0x47,0x53,0x02,0x0D,0x0A])
        appendBytes([0x40,0x53,0x54,0x50,0x5A,0x0A,0x14,0x14,0x14,0x14,0x14,0x14,0x5A,0x64,0x50,0x50,0x50,0x50,0x50,0x50,0x0D,0x0A])
        appendBytes([0x40,0x53,0x50,0x50,0x00])
        appendBytes([0x40,0x3C,0x00,0x00,0x00,0x00,0x00,0x00])
        
        // 遍历每一行像素
        for i in 0..<height {
            appendBytes([0x23,0x3C])
            
            var prev = -1
            var count = 0
            
            for j in 0..<width {
                let pixel = pixels[width * i + j]
                let r = Int((pixel >> 16) & 0xFF)
                let g = Int((pixel >> 8) & 0xFF)
                let b = Int(pixel & 0xFF)
                
                var grey = Int(Double(r) * 0.3 + Double(g) * 0.59 + Double(b) * 0.11)
                let mathFlag = grey > 140 ? 0 : 1
                
                // RLE 压缩逻辑
                if prev == -1 {
                    prev = mathFlag
                    count = 1
                } else if mathFlag == prev {
                    count += 1
                    if count == 256 {
                        if count == 1 {
                            appendBytes([prev == 0 ? 0x00 : 0x02])
                        } else {
                            appendBytes([prev == 0 ? 0x80 : 0x81, 0xFF])
                        }
                        count = 0
                    }
                } else {
                    if count == 1 {
                        appendBytes([prev == 0 ? 0x00 : 0x02])
                    } else if count > 1 {
                        appendBytes([prev == 0 ? 0x80 : 0x81, UInt8((count - 1) & 0xFF)])
                    }
                    prev = mathFlag
                    count = 1
                }
                
                grey = (Int(alpha) | (grey << 16) | (grey << 8) | grey)
                pixels[width * i + j] = UInt32(grey)
            }
            
            // 行结束，补尾
            if count == 1 {
                appendBytes([prev == 0 ? 0x00 : 0x02])
            } else if count > 1 {
                appendBytes([prev == 0 ? 0x80 : 0x81, UInt8((count - 1) & 0xFF)])
            }
            
            appendBytes([0x23,0x3E])
            
            if i == height - 1 {
                appendBytes([0x40,0x3E,0x0D,0x0A])
                appendBytes([0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                             0x00,0x00,0x00,0x00])
            }
            
//            if (i + 1) % compressLine == 0 {
//                let completePart = Data(grayArray)
//                if let compressed = spliteZLibData(completePart) {
//                    baos.append(compressed)
//                }
//                grayArray.removeAll()
//            }
        }
        
        if !grayArray.isEmpty {
            let completePart = Data(grayArray)
            if let compressed = spliteZLibData(completePart) {
                baos.append(compressed)
            }
            grayArray.removeAll()
        }
        
        return [UInt8](baos as Data)
    }
//    func showAngenlLoadingAlert() {
//        DispatchQueue.main.async {
//            self.dismissLoadingAlert()  // 先确保旧的关闭
//            let alert = UIAlertController(
//                title: self.languageFile.getNoticeded(forLanguage: self.languageCode!),
//                message: "\n\n",
//                preferredStyle: .alert
//            )
//            
//            let indicator = UIActivityIndicatorView(style: .medium)
//            indicator.center = CGPoint(x: 135.0, y: 65.5)
//            indicator.color = .gray
//            indicator.startAnimating()
//            alert.view.addSubview(indicator)
//            
//            self.alertAngenlController = alert
//            self.present(alert, animated: true, completion: nil)
//        }
//    }
    func showAngenlLoadingAlert() {
        // ✅ 先在主线程异步执行，保证 UI 有机会立即刷新
        DispatchQueue.main.async {
            self.dismissLoadingAlert()  // 关闭旧的 alert

            // 再包一层异步，确保 alert 在下一帧被渲染（更快显示）
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                let alert = UIAlertController(
                    title: self.languageFile.getNoticeded(forLanguage: self.languageCode!),
                    message: "\n\n",
                    preferredStyle: .alert
                )

                let indicator = UIActivityIndicatorView(style: .medium)
                indicator.center = CGPoint(x: 135.0, y: 65.5)
                indicator.color = .gray
                indicator.startAnimating()
                alert.view.addSubview(indicator)

                self.alertAngenlController = alert
                self.present(alert, animated: true, completion: nil)
            }
        }
    }


    func dismissAngenlLoadingAlert() {
        DispatchQueue.main.async {
            if let alert = self.alertAngenlController {
                alert.dismiss(animated: true, completion: nil)
                self.alertAngenlController = nil
            }
        }
    }
    
    //==================================
}



