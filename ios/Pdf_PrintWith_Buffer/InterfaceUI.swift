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
        label.text = languageFile.getPrint_preview(forLanguage: languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)
        let rightImage = UIImage(named: "image")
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
        clearList()
        Makezero()
        self.dismiss(animated: true, completion: nil)
        }
    @objc func leftButtonTapped() {
        clearList()
        Makezero()
        self.dismiss(animated: true, completion: nil)
    }

    @objc func rightButtonTapped() {
       Makezero()
        self.dismiss(animated: true, completion: nil)
    }
    func  clearList()
    {if !allpdfimages.isEmpty {
            allpdfimages.removeAll()
            if allpdfimages.isEmpty {
            } else {
            }
        } else {
        }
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
}



