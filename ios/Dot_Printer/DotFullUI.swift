//
//  DotPrinterUI.swift
//  Runner
//
//  Created by sang on 2/7/24.
//

import Foundation
import UIKit
import SPIndicator
import BackgroundTasks
import AVFoundation
import  Network
import zlib
extension DotPrinterFullyViewController{
    func ui()
    {
        self.setupScrollView()
        self.setupToolbar()
        self.addImageView()
        showImage()
       
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageViewTapped))
              imageView.addGestureRecognizer(tapGesture)
              imageView.isUserInteractionEnabled = true
        self.checkDiffer()
        checkboxView.isHidden = true
        
        self.addStatusView()
        self.addPrinterNameView()
        self.addconstractview()
        self.addGetCopiesView()
        self.Ariultest()
        self.addMarginRight()
        self.marginDown()
        self.addPrintButton()
        
        //self.Ariultest()
        //delegate
        getCopiesTextField.delegate = self
        getCopiesTextField.delegate =  self
        
        marginRightTextField.delegate = self
        marginRightTextField.delegate =  self
        
        marginDownTextField.delegate = self
        marginDownTextField.delegate =  self
        if let constractvaluee = retrieveTextFromUserDefaults(key: "dotconstract") {
            self.contractConnectionStatusLabel.text = constractvaluee
            self.dotVariable.selectedOption = constractvaluee
            
        }
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == getCopiesTextField {
            getCopiesTextField.resignFirstResponder()
               }
        if textField == marginRightTextField {
            marginRightTextField.resignFirstResponder()
               }
        if textField == marginDownTextField {
            marginDownTextField.resignFirstResponder()
               }
         return true
     }
    
    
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
        //2025-10-12 by angnel================
        //let rightImage = UIImage(named: "Group(2)")//"Group(2) (1)"
        let rightImage = UIImage(
            named: self.isDotIpAddress(getDotIpAddress) ? "wifi-01" : "bluetoothimage"
        )
       
//        if let image = rightImage {
//            // ✅ 统一调整到 24×24 尺寸
//            let targetSize = CGSize(width: 24, height: 24)
//            let renderer = UIGraphicsImageRenderer(size: targetSize)
//            let resizedImage = renderer.image { _ in
//                image.draw(in: CGRect(origin: .zero, size: targetSize))
//            }
//            
//        }

        //=====================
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
        self.stopSilence()
        self.endBack()
        self.connection?.cancel()
        self.connection = nil
        self.start = false
    }
    @objc func toolbarTapped() {
        //2025-10-13 by angenl=================
//           self.dotVariable.timer?.invalidate()
//        self.mPlayer?.volume = 0.0
//
//            self.removeandrefresh()
//            self.stopSilence()
//            self.endBack()
//            self.connection?.cancel()
//            self.connection = nil
//            self.start = false
//
//            self.dismiss()
//==================================

        }
    @objc func leftButtonTapped() {
        self.dotVariable.timer?.invalidate()
            self.removeandrefresh()
        self.mPlayer?.volume = 0.0

             self.stopSilence()
             self.endBack()
             self.connection?.cancel()
             self.connection = nil
             self.start = false

            self.dismiss()


    }
//    func fetchModelNo(completion: @escaping ([String]) -> Void) {
//        guard let url = URL(string: "https://jiapuv.com:8033/tht/allWifiModelInfo") else {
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
//                        if let type = model["type"] as? String {
//                            if type.lowercased()  == "dot plus"
//                            {
//                                if let modelNo = model["defaultHeight"] as? String {
//                                    modelNoList.append(modelNo)
//                                }
//                            }
//                        }
//
//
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
    func fetchModelNo(completion: @escaping ([String]) -> Void) {
        // 准备一个 UserDefaults 的键名
        let userDefaultsKey = "DotallwifiModelInfoList"

        // 请求地址
        //let urlString = "https://jiapuv.com:8033/tht/allWifiModelInfo"
        let urlString = "https://grozziieget.zjweiting.com:8033/tht/allWifiModelInfo"
        // 如果 URL 转换失败，就直接回退到本地
        guard let url = URL(string: urlString) else {
            print("Invalid URL.")
            // 回退本地
            var storedList = [String]()
            if let storedData = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] {
                storedList = storedData
            }
            completion(storedList)
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        // 发起网络请求
        let task = URLSession.shared.dataTask(with: request) { data, response, error in

            // 如果网络请求报错，也回退本地
            if let error = error {
                print("Error: \(error.localizedDescription)")
                var storedList = [String]()
                if let storedData = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] {
                    storedList = storedData
                }
                completion(storedList)
                return
            }

            // 如果 data 为空，也回退本地
            guard let data = data else {
                print("No data received.")
                var storedList = [String]()
                if let storedData = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] {
                    storedList = storedData
                }
                completion(storedList)
                return
            }

            do {
                // JSON 解析
                let json = try JSONSerialization.jsonObject(with: data, options: [])
                var modelNoList: [String] = []

                // 遍历服务器返回的数组，筛选 type = "dot plus"，取 "defaultHeight"
                if let models = json as? [[String: Any]] {
                    for model in models {
                        if let type = model["type"] as? String,
                           type.lowercased() == "dot plus" {
                            if let defaultHeight = model["defaultHeight"] as? String {
                                modelNoList.append(defaultHeight)
                            }
                        }
                    }
                }

                // 如果拿到的 modelNoList 非空
                if !modelNoList.isEmpty {
                    // 检查本地是否已有非空数据
                    var storedList = [String]()
                    if let storedData = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] {
                        storedList = storedData
                    }

                    // 若本地是空，则存储；否则不覆盖（可根据需求调整）
                    if storedList.isEmpty {
                        UserDefaults.standard.set(modelNoList, forKey: userDefaultsKey)
                        print("本地为空，已将网络数据写入 UserDefaults。")
                    } else {
                        print("本地已有非空数据，不覆盖存储。")
                    }

                    // 最终把网络数据传回给外部
                    completion(modelNoList)

                } else {
                    // 如果网络数组为空，回退本地
                    print("Network result is empty, fallback to local.")
                    var storedList = [String]()
                    if let storedData = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] {
                        storedList = storedData
                    }
                    completion(storedList)
                }

            } catch {
                // 解析失败，回退本地
                print("Error parsing JSON: \(error.localizedDescription)")
                var storedList = [String]()
                if let storedData = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] {
                    storedList = storedData
                }
                completion(storedList)
            }
        }

        task.resume()
    }

    @objc func rightButtonTapped() {

       //2025-08-06 by angenl=================
//                DispatchQueue.main.async {
//                    let storyboard = UIStoryboard(name: "Main", bundle: nil)
//                    let secondController = storyboard.instantiateViewController(withIdentifier: "blesettings") as! BluetoothSettingsPageController
//                    secondController.blevariable.languageCode = self.languageCode
//                    self.present(secondController, animated: true, completion: nil)
//                }
//
       //================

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
    func showImage() {
        if self.dotVariable.currentIndex < self.dotVariable.allpdfimages.count {
            if let image = convertDataToRotatedImage(self.dotVariable.allpdfimages[self.dotVariable.currentIndex]) {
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
        self.dotVariable.currentIndex += 1
        if self.dotVariable.currentIndex >= self.dotVariable.allpdfimages.count {
            self.dotVariable.currentIndex = 0
        }
        updateIndexLabel()
        showImage()
    }
  func updateIndexLabel() {
      let totalImages = self.dotVariable.allpdfimages.count
      let currentIndexToShow = self.dotVariable.currentIndex + 1
      label.text = "\(currentIndexToShow)/\(totalImages)"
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
        checkboxImageView.image = UIImage(named: self.dotVariable.isChecked ? "approved" : "unchecked")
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
        plusImageView.image = UIImage(named: self.dotVariable.isChecked_plus ? "approved" : "unchecked")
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
        self.dotVariable.isChecked_plus.toggle()
        plusImageView.image = UIImage(named: self.dotVariable.isChecked_plus ? "approved" : "unchecked")
    }
    @objc func checkboxViewTapped1() {
        self.dotVariable.isChecked_plus.toggle()
        plusImageView.image = UIImage(named: self.dotVariable.isChecked_plus ? "approved" : "unchecked")
    }
    @objc func checkboxViewTapped() {
        self.dotVariable.isChecked.toggle()
        checkboxImageView.image = UIImage(named: self.dotVariable.isChecked ? "approved" : "unchecked")
    }
        @objc func checkboxTapped() {
            self.dotVariable.isChecked.toggle()
            checkboxImageView.image = UIImage(named: self.dotVariable.isChecked ? "approved" : "unchecked")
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
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(statusViewTapped11))
        statusView.addGestureRecognizer(tapGesture)

        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "printer_connected")
        statusView.addSubview(imageView)

        printerLabel.translatesAutoresizingMaskIntoConstraints = false
        printerLabel.textAlignment = .left
        printerLabel.textColor = UIColor.black
        printerLabel.text = languageFile.getPrinter(forLanguage: languageCode!)
        printerLabel.font = UIFont.systemFont(ofSize: 16.0)

        connectionStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        connectionStatusLabel.textAlignment = .right
        connectionStatusLabel.font = UIFont.systemFont(ofSize: 16.0)
        printerLabel.text = languageFile.connectedvia(forLanguage: languageCode!)

       /*
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(statusViewTapped))
        statusView.addGestureRecognizer(tapGesture)
        */

        statusView.addSubview(printerLabel)
        statusView.addSubview(connectionStatusLabel)

        updateConnectionStatus()

        self.dotVariable.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateConnectionStatus), userInfo: nil, repeats: true)

        NSLayoutConstraint.activate([
            statusView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            statusView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            statusView.topAnchor.constraint(equalTo: checkboxView.bottomAnchor, constant: -50),
            statusView.heightAnchor.constraint(equalToConstant: 0),

            imageView.leadingAnchor.constraint(equalTo: statusView.leadingAnchor, constant: 10),
            imageView.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 25),
            imageView.heightAnchor.constraint(equalToConstant: 25),

            printerLabel.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 10),
            printerLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),

            connectionStatusLabel.trailingAnchor.constraint(equalTo: statusView.trailingAnchor, constant: -10),
            connectionStatusLabel.centerYAnchor.constraint(equalTo: statusView.centerYAnchor),
        ])
    }

    func addPrinterNameView(){
        printerNameView.isHidden = true
        printerNameView.translatesAutoresizingMaskIntoConstraints = false
         printerNameView.backgroundColor = UIColor.white
         printerNameView.layer.borderColor = UIColor.gray.cgColor
         printerNameView.layer.borderWidth = 1.0
         printerNameView.layer.cornerRadius = 10
         printerNameView.layer.masksToBounds = true
         scrollView.addSubview(printerNameView)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(statusViewTapped))
        printerNameView.addGestureRecognizer(tapGesture)

         let imageView = UIImageView()
         imageView.translatesAutoresizingMaskIntoConstraints = false
         imageView.contentMode = .scaleAspectFit
         imageView.image = UIImage(named: "printerrr") // Replace with your actual image name
         printerNameView.addSubview(imageView)


        printerNameLabel.translatesAutoresizingMaskIntoConstraints = false
        printerNameLabel.textAlignment = .left
        printerNameLabel.textColor = UIColor.black
        printerNameLabel.font = UIFont.systemFont(ofSize: 16.0)
        printerNameLabel.text = languageFile.connectedprintername(forLanguage: languageCode!)
         printerNameView.addSubview(printerNameLabel)


        connectionDeviceLabel.translatesAutoresizingMaskIntoConstraints = false
        connectionDeviceLabel.textAlignment = .right
        connectionDeviceLabel.textColor = UIColor.black
        connectionDeviceLabel.text = languageFile.getNotConnected(forLanguage: languageCode!)
        connectionDeviceLabel.font = UIFont.systemFont(ofSize: 16.0)
         printerNameView.addSubview(connectionDeviceLabel)

         NSLayoutConstraint.activate([
             printerNameView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
             printerNameView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
             printerNameView.topAnchor.constraint(equalTo: statusView.bottomAnchor, constant: 10),
             printerNameView.heightAnchor.constraint(equalToConstant: 0),

             imageView.leadingAnchor.constraint(equalTo: printerNameView.leadingAnchor, constant: 10),
             imageView.centerYAnchor.constraint(equalTo: printerNameView.centerYAnchor),
             imageView.widthAnchor.constraint(equalToConstant: 25),
             imageView.heightAnchor.constraint(equalToConstant: 25),

             printerNameLabel.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 10),
             printerNameLabel.centerYAnchor.constraint(equalTo: printerNameView.centerYAnchor),

             connectionDeviceLabel.trailingAnchor.constraint(equalTo: printerNameView.trailingAnchor, constant: -10),
             connectionDeviceLabel.centerYAnchor.constraint(equalTo: printerNameView.centerYAnchor),
         ])
    }
    @objc func statusViewTapped11()
    {

    }
    @objc func statusViewTapped()
    {


       /*
        fetchModelNo { modelNoList in
                    DispatchQueue.main.async {
                        let storyboard = UIStoryboard(name: "Main", bundle: nil)
                        let secondController = storyboard.instantiateViewController(withIdentifier: "dot_device222") as! DotDeviceListController

                        secondController.deviceListVeriable.languageCode = self.languageCode
                        secondController.deviceListVeriable.defaultHeightList = modelNoList
                      self.present(secondController, animated: true, completion: nil)
                    }
                }
        */

        self.dotVariable.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateConnectionStatus), userInfo: nil, repeats: true)
                    DispatchQueue.main.async {
                        let storyboard = UIStoryboard(name: "Main", bundle: nil)
                        let secondController = storyboard.instantiateViewController(withIdentifier: "dot_device222") as! DotDeviceListController

                        secondController.deviceListVeriable.languageCode = self.languageCode
                        secondController.isfalied = self.isfalied
                        secondController.deviceListVeriable.defaultHeightList = []
                        secondController.delegate = self
                      self.present(secondController, animated: true, completion: nil)
                    }

    }
    func addconstractview(){
        contractView.translatesAutoresizingMaskIntoConstraints = false
            contractView.backgroundColor = UIColor.white
            contractView.layer.borderColor = UIColor.gray.cgColor
            contractView.layer.borderWidth = 1.0
            contractView.layer.cornerRadius = 10
            contractView.layer.masksToBounds = true
            scrollView.addSubview(contractView)
        let tapGesture2 = UITapGestureRecognizer(target: self, action: #selector(constracttapped))
        contractView.isUserInteractionEnabled = true
        contractView.addGestureRecognizer(tapGesture2)

            let contractImageView = UIImageView()
            contractImageView.translatesAutoresizingMaskIntoConstraints = false
            contractImageView.contentMode = .scaleAspectFit
            contractImageView.image = UIImage(named: "mmm") // Replace with your actual image name
            contractView.addSubview(contractImageView)

             contractPrinterLabel = UILabel()
            contractPrinterLabel.translatesAutoresizingMaskIntoConstraints = false
            contractPrinterLabel.textAlignment = .left
            contractPrinterLabel.textColor = UIColor.black
        contractPrinterLabel.font = UIFont.systemFont(ofSize: 16.0)
        contractPrinterLabel.text = languageFile.getConstract(forLanguage: languageCode!)
            contractView.addSubview(contractPrinterLabel)

             contractConnectionStatusLabel = UILabel()
            contractConnectionStatusLabel.translatesAutoresizingMaskIntoConstraints = false
            contractConnectionStatusLabel.textAlignment = .right
            contractConnectionStatusLabel.textColor = UIColor.black
            contractConnectionStatusLabel.text = "220" // Set the appropriate text
             contractConnectionStatusLabel.backgroundColor = UIColor(hex: "#EBF0F3") // Replace with your actual hex color
           contractConnectionStatusLabel.layer.cornerRadius = 5
          contractConnectionStatusLabel.layer.masksToBounds = true
        contractConnectionStatusLabel.font = UIFont.systemFont(ofSize: 16.0)
        contractConnectionStatusLabel.textAlignment = .center
           contractView.addSubview(contractConnectionStatusLabel)
            contractView.addSubview(contractConnectionStatusLabel)
            
            NSLayoutConstraint.activate([
                contractView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
                contractView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
                contractView.topAnchor.constraint(equalTo: printerNameView.bottomAnchor, constant: 10),
                contractView.heightAnchor.constraint(equalToConstant: 50),
                
                contractImageView.leadingAnchor.constraint(equalTo: contractView.leadingAnchor, constant: 10),
                contractImageView.centerYAnchor.constraint(equalTo: contractView.centerYAnchor),
                contractImageView.widthAnchor.constraint(equalToConstant: 25),
                contractImageView.heightAnchor.constraint(equalToConstant: 25),
                
                contractPrinterLabel.leadingAnchor.constraint(equalTo: contractImageView.trailingAnchor, constant: 10),
                contractPrinterLabel.centerYAnchor.constraint(equalTo: contractView.centerYAnchor),
                
                contractConnectionStatusLabel.trailingAnchor.constraint(equalTo: contractView.trailingAnchor, constant: -10),
                contractConnectionStatusLabel.centerYAnchor.constraint(equalTo: contractView.centerYAnchor),
                contractConnectionStatusLabel.widthAnchor.constraint(equalToConstant: 110),
                contractConnectionStatusLabel.heightAnchor.constraint(equalToConstant: 40),
            ])
    }
    @objc func constracttapped() {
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
        if let defaultIndex = self.dotVariable.listofconstract.firstIndex(of: self.dotVariable.selectedOption!) {
                    pickerView.selectRow(defaultIndex, inComponent: 0, animated: false)
                }
    }
    func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
        let attributedString = NSAttributedString(string: self.dotVariable.listofconstract[row], attributes: [NSAttributedString.Key.foregroundColor: UIColor.black])
        return attributedString
    }

        func numberOfComponents(in pickerView: UIPickerView) -> Int {
            return 1
        }

        func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
            return self.dotVariable.listofconstract.count
        }

        func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
            return self.dotVariable.listofconstract[row]
        }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        self.dotVariable.selectedOption = self.dotVariable.listofconstract[row]
        if let defaultIndex = self.dotVariable.listofconstract.firstIndex(of: self.dotVariable.listofconstract[row]) {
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
        if let selectedOption = self.dotVariable.selectedOption {
            contractConnectionStatusLabel.text = selectedOption
            //2025-11-03 by angenl======================
            saveTextToUserDefaults(text:  selectedOption, key: "dotconstract")
            //=======================================
                }
        pickerView.isHidden = true
               toolbar.isHidden = true
    }
    //
    
    func addGetCopiesView() {
        
        getCopiesView.translatesAutoresizingMaskIntoConstraints = false
        getCopiesView.backgroundColor = UIColor.white
        getCopiesView.layer.borderColor = UIColor.gray.cgColor
        getCopiesView.layer.borderWidth = 1.0
        getCopiesView.layer.cornerRadius = 10
        getCopiesView.layer.masksToBounds = true
        scrollView.addSubview(getCopiesView)
        
        
        getCopiesImageView.translatesAutoresizingMaskIntoConstraints = false
        getCopiesImageView.contentMode = .scaleAspectFit
        getCopiesImageView.image = UIImage(named: "copy_image") // Replace with your actual image name
        getCopiesView.addSubview(getCopiesImageView)
        
        
        getCopiesLabel.translatesAutoresizingMaskIntoConstraints = false
        getCopiesLabel.textAlignment = .left
        getCopiesLabel.textColor = UIColor.black
        getCopiesLabel.text = languageFile.getCopies(forLanguage: languageCode!)
        getCopiesLabel.font = UIFont.systemFont(ofSize: 16.0)
        getCopiesView.addSubview(getCopiesLabel)
        
        
        getCopiesTextField.translatesAutoresizingMaskIntoConstraints = false
        getCopiesTextField.font = UIFont.systemFont(ofSize: 16.0)
        getCopiesTextField.textAlignment = .right
        getCopiesTextField.textColor = UIColor.black
        getCopiesTextField.placeholder = "Enter copies"
        getCopiesTextField.backgroundColor = UIColor(hex: "#EBF0F3") // Replace with your actual hex color
        getCopiesTextField.layer.cornerRadius = 5
        getCopiesTextField.layer.masksToBounds = true
        getCopiesTextField.textAlignment = .center
        getCopiesTextField.text =  "1"
        getCopiesView.addSubview(getCopiesTextField)
        
        NSLayoutConstraint.activate([
            getCopiesView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            getCopiesView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            getCopiesView.topAnchor.constraint(equalTo: contractView.bottomAnchor, constant: 10),
            getCopiesView.heightAnchor.constraint(equalToConstant: 50),
            
            getCopiesImageView.leadingAnchor.constraint(equalTo: getCopiesView.leadingAnchor, constant: 10),
            getCopiesImageView.centerYAnchor.constraint(equalTo: getCopiesView.centerYAnchor),
            getCopiesImageView.widthAnchor.constraint(equalToConstant: 25),
            getCopiesImageView.heightAnchor.constraint(equalToConstant: 25),
            
            getCopiesLabel.leadingAnchor.constraint(equalTo: getCopiesImageView.trailingAnchor, constant: 10),
            getCopiesLabel.centerYAnchor.constraint(equalTo: getCopiesView.centerYAnchor),
            
            getCopiesTextField.trailingAnchor.constraint(equalTo: getCopiesView.trailingAnchor, constant: -10),
            getCopiesTextField.centerYAnchor.constraint(equalTo: getCopiesView.centerYAnchor),
            getCopiesTextField.widthAnchor.constraint(equalToConstant: 110),
            getCopiesTextField.heightAnchor.constraint(equalToConstant: 40),
        ])
    }
    func addAdditionalView() {
        
        additionalView.translatesAutoresizingMaskIntoConstraints = false
        additionalView.backgroundColor = UIColor.white
        additionalView.layer.borderColor = UIColor.gray.cgColor
        additionalView.layer.borderWidth = 1.0
        additionalView.layer.cornerRadius = 10
        additionalView.layer.masksToBounds = true
        scrollView.addSubview(additionalView)
        
        let additionalImageView = UIImageView()
        additionalImageView.translatesAutoresizingMaskIntoConstraints = false
        additionalImageView.contentMode = .scaleAspectFit
        additionalImageView.image = UIImage(named: "diiiiii") // Replace with your actual image name
        additionalView.addSubview(additionalImageView)
        
        let additionalLabel = UILabel()
        additionalLabel.translatesAutoresizingMaskIntoConstraints = false
        additionalLabel.textAlignment = .left
        additionalLabel.textColor = UIColor.black
        additionalLabel.text = languageFile.getDirection(forLanguage: languageCode!)
        additionalView.addSubview(additionalLabel)
        
        let additionalSubview = UIView()
        additionalSubview.translatesAutoresizingMaskIntoConstraints = false
        additionalSubview.backgroundColor = UIColor.lightGray // Replace with your desired color
        additionalView.addSubview(additionalSubview)
        
        let rightSubview = UIView()
        rightSubview.translatesAutoresizingMaskIntoConstraints = false
        rightSubview.backgroundColor = UIColor.blue
        rightSubview.layer.borderColor = UIColor.white.cgColor
        rightSubview.layer.borderWidth = 1.0
        let tapGesture1 = UITapGestureRecognizer(target: self, action: #selector(checkboxViewTapped1))
        rightSubview.addGestureRecognizer(tapGesture1)
        additionalView.addSubview(rightSubview)
        
        let plusImageView = UIImageView()
        plusImageView.translatesAutoresizingMaskIntoConstraints = false
        plusImageView.contentMode = .scaleAspectFit
        plusImageView.image = UIImage(named: self.dotVariable.isChecked_plus ? "Group 258" : "Ellipse 99")
        rightSubview.addSubview(plusImageView)
        
        let plusLabel = UILabel()
        plusLabel.translatesAutoresizingMaskIntoConstraints = false
        plusLabel.textAlignment = .left
        plusLabel.textColor = UIColor.black
        plusLabel.text = "Your Plus Label" // Replace with your label text
        rightSubview.addSubview(plusLabel)
        
        NSLayoutConstraint.activate([
            additionalView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            additionalView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            additionalView.topAnchor.constraint(equalTo: getCopiesView.bottomAnchor, constant: 10),
            additionalView.heightAnchor.constraint(equalToConstant: 50),
            
            additionalImageView.leadingAnchor.constraint(equalTo: additionalView.leadingAnchor, constant: 10),
            additionalImageView.centerYAnchor.constraint(equalTo: additionalView.centerYAnchor),
            additionalImageView.widthAnchor.constraint(equalToConstant: 25),
            additionalImageView.heightAnchor.constraint(equalToConstant: 25),
            
            additionalLabel.leadingAnchor.constraint(equalTo: additionalImageView.trailingAnchor, constant: 10),
            additionalLabel.centerYAnchor.constraint(equalTo: additionalView.centerYAnchor),
            
            additionalSubview.leadingAnchor.constraint(equalTo: additionalLabel.trailingAnchor, constant: 10),
            additionalSubview.trailingAnchor.constraint(equalTo: additionalView.trailingAnchor, constant: -10),
            additionalSubview.topAnchor.constraint(equalTo: additionalView.topAnchor, constant: 10),
            additionalSubview.bottomAnchor.constraint(equalTo: additionalView.bottomAnchor, constant: -10),
            
            rightSubview.leadingAnchor.constraint(equalTo: additionalLabel.trailingAnchor, constant: 10),
            rightSubview.trailingAnchor.constraint(equalTo: additionalView.trailingAnchor, constant: -10),
            rightSubview.topAnchor.constraint(equalTo: additionalView.topAnchor),
            rightSubview.bottomAnchor.constraint(equalTo: additionalView.bottomAnchor),
            
            plusImageView.leadingAnchor.constraint(equalTo: rightSubview.leadingAnchor, constant: 10),
            plusImageView.centerYAnchor.constraint(equalTo: rightSubview.centerYAnchor),
            plusImageView.widthAnchor.constraint(equalToConstant: 25),
            plusImageView.heightAnchor.constraint(equalToConstant: 25),
            
            plusLabel.leadingAnchor.constraint(equalTo: plusImageView.trailingAnchor, constant: 10),
            plusLabel.centerYAnchor.constraint(equalTo: rightSubview.centerYAnchor),
            plusLabel.trailingAnchor.constraint(equalTo: rightSubview.trailingAnchor, constant: -10),
        ])
    }
    //
   
    func addMarginRight() {
        marginRightView.translatesAutoresizingMaskIntoConstraints = false
        marginRightView.backgroundColor = UIColor.white
        marginRightView.layer.borderColor = UIColor.gray.cgColor
        marginRightView.layer.borderWidth = 1.0
        marginRightView.layer.cornerRadius = 10
        marginRightView.layer.masksToBounds = true
        scrollView.addSubview(marginRightView)
        
        let marginRightImageView = UIImageView()
        marginRightImageView.translatesAutoresizingMaskIntoConstraints = false
        marginRightImageView.contentMode = .scaleAspectFit
        marginRightImageView.image = UIImage(named: "downn") // Replace with your actual image name
        marginRightView.addSubview(marginRightImageView)
        
        let marginRightLabel = UILabel()
        marginRightLabel.translatesAutoresizingMaskIntoConstraints = false
        marginRightLabel.textAlignment = .left
        marginRightLabel.textColor = UIColor.black
        marginRightLabel.font = UIFont.systemFont(ofSize: 16.0)
        marginRightLabel.text = languageFile.getMarginRight(forLanguage: languageCode!)
        marginRightView.addSubview(marginRightLabel)
        
       
        marginRightTextField.translatesAutoresizingMaskIntoConstraints = false
        marginRightTextField.textAlignment = .right
        marginRightTextField.textColor = UIColor.black
        marginRightTextField.placeholder = "Enter copies"
        marginRightTextField.backgroundColor = UIColor(hex: "#EBF0F3") // Replace with your actual hex color
        marginRightTextField.layer.cornerRadius = 5
        marginRightTextField.layer.masksToBounds = true
        marginRightTextField.font = UIFont.systemFont(ofSize: 16.0)
        marginRightTextField.textAlignment = .center
        marginRightTextField.text =  "0"
        marginRightTextField.keyboardType = .default
        marginRightView.addSubview(marginRightTextField)
        
        NSLayoutConstraint.activate([
            marginRightView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            marginRightView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            marginRightView.topAnchor.constraint(equalTo: ariulView.bottomAnchor, constant: 10),
            marginRightView.heightAnchor.constraint(equalToConstant: 50),
            
            marginRightImageView.leadingAnchor.constraint(equalTo: marginRightView.leadingAnchor, constant: 10),
            marginRightImageView.centerYAnchor.constraint(equalTo: marginRightView.centerYAnchor),
            marginRightImageView.widthAnchor.constraint(equalToConstant: 25),
            marginRightImageView.heightAnchor.constraint(equalToConstant: 25),
            
            marginRightLabel.leadingAnchor.constraint(equalTo: marginRightImageView.trailingAnchor, constant: 10),
            marginRightLabel.centerYAnchor.constraint(equalTo: marginRightView.centerYAnchor),
            
            marginRightTextField.trailingAnchor.constraint(equalTo: marginRightView.trailingAnchor, constant: -10),
            marginRightTextField.centerYAnchor.constraint(equalTo: marginRightView.centerYAnchor),
            marginRightTextField.widthAnchor.constraint(equalToConstant: 110),
            marginRightTextField.heightAnchor.constraint(equalToConstant: 40),
        ])
        //addDoneAndCancelButtonOnKeyboard()
    }
    func addDoneAndCancelButtonOnKeyboard() {
            let toolbar = UIToolbar()
            toolbar.sizeToFit()
            let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelButto22nTapped))
            let doneButton = UIBarButtonItem(title: "OK", style: .done, target: self, action: #selector(doneButtonTapped))
            let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            toolbar.setItems([cancelButton, flexSpace, doneButton], animated: false)
            marginRightTextField.inputAccessoryView = toolbar
        }

        @objc func doneButtonTapped() {
            marginRightTextField.resignFirstResponder()
            
        }

        @objc func cancelButto22nTapped() {
            marginRightTextField.resignFirstResponder()
            
        }
    func marginDown()
    {
        
          marginDownView.translatesAutoresizingMaskIntoConstraints = false
          marginDownView.backgroundColor = UIColor.white
          marginDownView.layer.borderColor = UIColor.gray.cgColor
          marginDownView.layer.borderWidth = 1.0
          marginDownView.layer.cornerRadius = 10
          marginDownView.layer.masksToBounds = true
          scrollView.addSubview(marginDownView)
          
          let marginDownImageView = UIImageView()
          marginDownImageView.translatesAutoresizingMaskIntoConstraints = false
          marginDownImageView.contentMode = .scaleAspectFit
          marginDownImageView.image = UIImage(named: "oole") // Replace with your actual image name
          marginDownView.addSubview(marginDownImageView)
          
          let marginDownLabel = UILabel()
          marginDownLabel.translatesAutoresizingMaskIntoConstraints = false
          marginDownLabel.textAlignment = .left
          marginDownLabel.textColor = UIColor.black
        marginDownLabel.font = UIFont.systemFont(ofSize: 16.0)
        marginDownLabel.text = languageFile.getmarginDown(forLanguage: languageCode!)
          marginDownView.addSubview(marginDownLabel)
          
          
          marginDownTextField.translatesAutoresizingMaskIntoConstraints = false
          marginDownTextField.textAlignment = .right
          marginDownTextField.textColor = UIColor.black
        marginDownTextField.font = UIFont.systemFont(ofSize: 16.0)
          marginDownTextField.placeholder = "Enter something"
          marginDownTextField.backgroundColor = UIColor(hex: "#EBF0F3") // Replace with your actual hex color
          marginDownTextField.layer.cornerRadius = 5
          marginDownTextField.layer.masksToBounds = true
          marginDownTextField.textAlignment = .center
          marginDownTextField.text =  "0"
        marginDownTextField.keyboardType = .default
          marginDownView.addSubview(marginDownTextField)
          
          NSLayoutConstraint.activate([
              marginDownView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
              marginDownView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
              marginDownView.topAnchor.constraint(equalTo: marginRightView.bottomAnchor, constant: 10),
              marginDownView.heightAnchor.constraint(equalToConstant: 50),
              
              marginDownImageView.leadingAnchor.constraint(equalTo: marginDownView.leadingAnchor, constant: 10),
              marginDownImageView.centerYAnchor.constraint(equalTo: marginDownView.centerYAnchor),
              marginDownImageView.widthAnchor.constraint(equalToConstant: 25),
              marginDownImageView.heightAnchor.constraint(equalToConstant: 25),
              
              marginDownLabel.leadingAnchor.constraint(equalTo: marginDownImageView.trailingAnchor, constant: 10),
              marginDownLabel.centerYAnchor.constraint(equalTo: marginDownView.centerYAnchor),
              
              marginDownTextField.trailingAnchor.constraint(equalTo: marginDownView.trailingAnchor, constant: -10),
              marginDownTextField.centerYAnchor.constraint(equalTo: marginDownView.centerYAnchor),
              marginDownTextField.widthAnchor.constraint(equalToConstant: 110),
              marginDownTextField.heightAnchor.constraint(equalToConstant: 40),
          ])
        //addDoneAndCancelButtonOnKeyboard1()
    }
    func addDoneAndCancelButtonOnKeyboard1() {
            let toolbar = UIToolbar()
            toolbar.sizeToFit()
            let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelButto22nTapped1))
            let doneButton = UIBarButtonItem(title: "OK", style: .done, target: self, action: #selector(doneButtonTapped1))
            let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            toolbar.setItems([cancelButton, flexSpace, doneButton], animated: false)
        marginDownTextField.inputAccessoryView = toolbar
        }

        @objc func doneButtonTapped1() {
            marginDownTextField.resignFirstResponder()
            
        }

        @objc func cancelButto22nTapped1() {
            marginDownTextField.resignFirstResponder()
            
        }
    func addPrintButton() {
        let buttonColor = UIColor(hex: self.dotVariable.hexColor)
       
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
            printButton.topAnchor.constraint(equalTo: marginDownView.bottomAnchor, constant: 10),
            printButton.heightAnchor.constraint(equalToConstant: 50),
            printButton.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -500),
        ])
    }
    func interfaceView() {
        // Create the interfaceView and set its properties
        let interfaceView = UIImageView()
        interfaceView.translatesAutoresizingMaskIntoConstraints = false
        interfaceView.backgroundColor = UIColor.white
        interfaceView.layer.borderColor = UIColor.gray.cgColor
        interfaceView.layer.borderWidth = 1.0
        interfaceView.layer.cornerRadius = 10
        interfaceView.layer.masksToBounds = true
        scrollView.addSubview(interfaceView)
        
        // Configure the image view
        let interfaceImageView = UIImageView()
        interfaceImageView.translatesAutoresizingMaskIntoConstraints = false
        interfaceImageView.contentMode = .scaleAspectFit
        interfaceImageView.image = UIImage(named: "oole") // Replace with your actual image name
        interfaceView.addSubview(interfaceImageView)
        
        // Configure the label
        let interfaceLabel = UILabel()
        interfaceLabel.translatesAutoresizingMaskIntoConstraints = false
        interfaceLabel.textAlignment = .left
        interfaceLabel.textColor = UIColor.black
        interfaceLabel.font = UIFont.systemFont(ofSize: 16.0)
        interfaceLabel.text = "rrrr"
        interfaceView.addSubview(interfaceLabel)
        
        // Configure the text field
        let interfaceTextField = UITextField()
        interfaceTextField.translatesAutoresizingMaskIntoConstraints = false
        interfaceTextField.textAlignment = .right
        interfaceTextField.textColor = UIColor.black
        interfaceTextField.font = UIFont.systemFont(ofSize: 16.0)
        interfaceTextField.placeholder = "Enter something"
        interfaceTextField.backgroundColor = UIColor(hex: "#EBF0F3") // Replace with your actual hex color
        interfaceTextField.layer.cornerRadius = 5
        interfaceTextField.layer.masksToBounds = true
        interfaceTextField.text = "0"
        interfaceView.addSubview(interfaceTextField)
        
        NSLayoutConstraint.activate([
            // Constraints for interfaceView
            interfaceView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 8),
            interfaceView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -8),
            interfaceView.topAnchor.constraint(equalTo: printButton.bottomAnchor, constant: 50), // Positioned 50px below printButton
            interfaceView.heightAnchor.constraint(equalToConstant: 50),
            
            // Constraints for interfaceImageView
            interfaceImageView.leadingAnchor.constraint(equalTo: interfaceView.leadingAnchor, constant: 10),
            interfaceImageView.centerYAnchor.constraint(equalTo: interfaceView.centerYAnchor),
            interfaceImageView.widthAnchor.constraint(equalToConstant: 25),
            interfaceImageView.heightAnchor.constraint(equalToConstant: 25),
            
            // Constraints for interfaceLabel
            interfaceLabel.leadingAnchor.constraint(equalTo: interfaceImageView.trailingAnchor, constant: 10),
            interfaceLabel.centerYAnchor.constraint(equalTo: interfaceView.centerYAnchor),
            
            // Constraints for interfaceTextField
            interfaceTextField.trailingAnchor.constraint(equalTo: interfaceView.trailingAnchor, constant: -10),
            interfaceTextField.centerYAnchor.constraint(equalTo: interfaceView.centerYAnchor),
            interfaceTextField.widthAnchor.constraint(equalToConstant: 110),
            interfaceTextField.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    func Ariultest() {
        
        ariulView.translatesAutoresizingMaskIntoConstraints = false
        ariulView.backgroundColor = UIColor.white
        ariulView.layer.borderColor = UIColor.gray.cgColor
        ariulView.layer.borderWidth = 1.0
        ariulView.layer.cornerRadius = 10
        ariulView.layer.masksToBounds = true
        scrollView.addSubview(ariulView)

        let ariulImageView = UIImageView()
        ariulImageView.translatesAutoresizingMaskIntoConstraints = false
        ariulImageView.contentMode = .scaleAspectFit
        ariulImageView.image = UIImage(named: "diiiiii") // Replace with your actual image name
        ariulView.addSubview(ariulImageView)

        let ariulLabel = UILabel()
        ariulLabel.translatesAutoresizingMaskIntoConstraints = false
        ariulLabel.textAlignment = .left
        ariulLabel.textColor = UIColor.black
        ariulLabel.text = languageFile.getDirection(forLanguage: languageCode!)
        ariulLabel.font = UIFont.systemFont(ofSize: 16.0)
        ariulView.addSubview(ariulLabel)

        // Add first checkbox
        let checkbox1 = CheckboxView()
        checkbox1.translatesAutoresizingMaskIntoConstraints = false
        //checkbox1.backgroundColor = UIColor(hex: "#EBF0F3") // Replace with your actual hex color
        checkbox1.layer.cornerRadius = 5
        checkbox1.layer.masksToBounds = true
        checkbox1.text = languageFile.getSingleDirection(forLanguage: languageCode!)
        checkbox1.isChecked = true
        ariulView.addSubview(checkbox1)

        // Add second checkbox
        let checkbox2 = CheckboxView()
        checkbox2.translatesAutoresizingMaskIntoConstraints = false
        //checkbox2.backgroundColor = UIColor(hex: "#EBF0F3") // Replace with your actual hex color
        checkbox2.layer.cornerRadius = 5
        checkbox2.layer.masksToBounds = true
        checkbox2.text = languageFile.getDoubleDirection(forLanguage: languageCode!)
        ariulView.addSubview(checkbox2)
        checkbox1.onClick = {
            checkbox1.isChecked = true
            checkbox2.isChecked = false
            self.dotVariable.value_direction = "1"
        }

        checkbox2.onClick = {
            self.dotVariable.value_direction = "2"
            checkbox2.isChecked = true
            checkbox1.isChecked = false
        }


        NSLayoutConstraint.activate([
            ariulView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            ariulView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            ariulView.topAnchor.constraint(equalTo: getCopiesView.bottomAnchor, constant: 10),
            ariulView.heightAnchor.constraint(equalToConstant: 50),

            ariulImageView.leadingAnchor.constraint(equalTo: ariulView.leadingAnchor, constant: 10),
            ariulImageView.centerYAnchor.constraint(equalTo: ariulView.centerYAnchor),
            ariulImageView.widthAnchor.constraint(equalToConstant: 25),
            ariulImageView.heightAnchor.constraint(equalToConstant: 25),

            ariulLabel.leadingAnchor.constraint(equalTo: ariulImageView.trailingAnchor, constant: 10),
            ariulLabel.centerYAnchor.constraint(equalTo: ariulView.centerYAnchor),

            checkbox1.leadingAnchor.constraint(equalTo: ariulLabel.trailingAnchor, constant: 45),
            checkbox1.centerYAnchor.constraint(equalTo: ariulView.centerYAnchor),
            checkbox1.widthAnchor.constraint(equalToConstant: 110),
            checkbox1.heightAnchor.constraint(equalToConstant: 40),

            checkbox2.leadingAnchor.constraint(equalTo: checkbox1.trailingAnchor, constant: 10),
            checkbox2.centerYAnchor.constraint(equalTo: ariulView.centerYAnchor),
            checkbox2.widthAnchor.constraint(equalToConstant: 110),
            checkbox2.heightAnchor.constraint(equalToConstant: 40)
        ])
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
    func showLoadingAlert() {
        DispatchQueue.main.async {
            self.dismissLoadingAlert()
            let alertController = UIAlertController(title: self.languageFile.getNoticeded(forLanguage: self.languageCode!), message: "\n\n", preferredStyle: .alert)
                    let indicator = UIActivityIndicatorView(style: .medium)
                    indicator.center = CGPoint(x: 135.0, y: 65.5)
                    indicator.color = .gray
                    indicator.startAnimating()
                    alertController.view.addSubview(indicator)
            self.present(alertController, animated: true, completion: nil)
        }
    }
    func dismissLoadingAlert() {
        DispatchQueue.main.async {
            if let alertController = self.dotVariable.alertController, alertController.isBeingPresented {
                alertController.dismiss(animated: true, completion: nil)
            }
        }
    }
    func showConnectingDialouge() {
            DispatchQueue.main.async {
                self.dismissLoadingAlert()
                let alertController = UIAlertController(title: self.languageFile.getconnectingdot(forLanguage: self.languageCode!), message: "\n\n", preferredStyle: .alert)
                        let indicator = UIActivityIndicatorView(style: .medium)
                        indicator.center = CGPoint(x: 135.0, y: 65.5)
                        indicator.color = .red
                        indicator.startAnimating()
                        alertController.view.addSubview(indicator)
                self.present(alertController, animated: true, completion: nil)
            }
        }
    func stopSilence(){
           mPlayer?.stop()
       }
    func playSilence() {
              guard let url = Bundle.main.url(forResource: "aha", withExtension: "mp3") else { return }
              do {
                  mPlayer = try AVAudioPlayer(contentsOf: url)
                  mPlayer?.numberOfLoops = -1 // 无限循环
                  //
                  if self.musiccode == "0"
                  {
                      mPlayer?.volume = 0.0//bo fang yin yue wu sheng
                  }
                  else
                  {
                      mPlayer?.volume = 1//bo fang yin yue  you sheng
                  }
                  mPlayer?.play()
              } catch {
                  print("Error creating AVAudioPlayer: \(error)")
              }
          }
    func beginTask() {
          print("begin=============")
          backIden = UIApplication.shared.beginBackgroundTask {
              print("将要挂起=============")
              self.endBack()
          }
      }
      func endBack() {
          print("end=============")
          UIApplication.shared.endBackgroundTask(backIden)
          self.backIden = .invalid
      }
    
    @objc func printButtonTapped(){
        
//2025-10-04 ble ZIP by angenl=====================
        
        if(!isDotIpAddress(self.getDotIpAddress))
        {
            DispatchQueue.main.async {
              

                //self.isConnectZIPBLE()
                //2025-11-03 by angenl================
                self.dotVariable.onstract_value = self.contractConnectionStatusLabel.text!
                //===================================
                self.isConnectBLEWithR()
                
            }
            
        }
        else{
            
                     self.stopSilence()
                     self.endBack()
                     self.connection?.cancel()
                     self.connection = nil
                     self.start = false
                     self.connection = nil
                     self.start = false
                        self.beginTask()
                        self.playSilence()
            
                        self.dotVariable.onstract_value = self.contractConnectionStatusLabel.text!
                        self.dotVariable.marginright_value = self.marginRightTextField.text!
                        self.dotVariable.margindown_value = self.marginDownTextField.text!
                        self.dotVariable.copycounter = self.getCopiesTextField.text!
            
                        self.dotVariable.onstract_value = (self.contractConnectionStatusLabel.text?.isEmpty == false ? self.contractConnectionStatusLabel.text : "default_value") ?? "default_value"
                        self.dotVariable.marginright_value = (self.marginRightTextField.text?.isEmpty == false ? self.marginRightTextField.text : "default_value") ?? "default_value"
                        self.dotVariable.margindown_value = (self.marginDownTextField.text?.isEmpty == false ? self.marginDownTextField.text : "default_value") ?? "default_value"
                        self.dotVariable.copycounter = (self.getCopiesTextField.text?.isEmpty == false ? self.getCopiesTextField.text : "default_value") ?? "default_value"
                        if  self.dotVariable.onstract_value.contains("default_value") ||   self.dotVariable.marginright_value.contains("default_value") || self.dotVariable.margindown_value.contains("default_value") || self.dotVariable.copycounter.contains("default_value")
                        {
                            self.stopSilence()
                            SPIndicator.present(title: self.languageFile.getFailed(forLanguage: languageCode!), message: self.languageFile.getFailed(forLanguage: languageCode!), preset: .error, from: .bottom)
                        }
                        else {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0001) {
                                self.showConnectingDialouge()
                                let key = "deviceuuiddot"
                               // saveTextToUserDefaults(text: "192.168.1.86", key: key)
            
                                if let targetip = retrieveTextFromUserDefaults(key: key) {
                                    self.dotVariable.targetip = targetip
                                    saveTextToUserDefaults(text:  self.dotVariable.onstract_value, key: "dotconstract")
                                    //
            
                                    self.dotVariable.timer?.invalidate()
                                    var width = Int(self.dotVariable.width)
                                    var height =  Int(self.dotVariable.height)
                                    let margindown_value = self.dotVariable.margindown_value
                                    let marginright_value = self.dotVariable.marginright_value
                                    let onstract_value =  self.dotVariable.onstract_value
                                    let targetWidth = 1440
                                    let allpdfimages: [Data] = self.dotVariable.allpdfimages
                                    let currentIndex = self.dotVariable.currentIndex
                                    let copyvalue = Int(self.getCopiesTextField.text!)
                                    //
                                    self.start =  true
                                    if let retrievedText = retrieveTextFromUserDefaults(key: "deviceuuiddot") {
                                        print("Retrieved text: \(retrievedText)")
                                    } else {
                                        print("No text found for the given key.")
                                    }
            
                                    //print("JJJJJJJJ\(self.dotVariable.targetip)")
            
            
                                     DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                         self.isprinting = true
                                         TCPIPCOnnectionManagerForPrint.shared.startTCPConnection(ipaddress: self.dotVariable.targetip)//self.dotVariable.targetip
                                         print("JJJJJJJJ\(self.dotVariable.targetip)") //192.168.0.109
                                         TCPIPCOnnectionManagerForPrint.shared.delegate = self
                                     }
            
                                }
                                else {
                                    DispatchQueue.main.async { [self] in
                                        stopSilence()
                                        self.dismissloading()
            
                                        SPIndicator.present(title: "\(self.languageFile.getPrint_Failed(forLanguage: self.languageCode!))", message: "\(self.languageFile.getPrint_Failed_message_2(forLanguage: self.languageCode!))", preset: .error, from: .bottom)
                                    }
                                }
                        }
            
            
            
                            }
            
        }
        
        

        
        

        //==========================================
       
     
    }
    func convertDataToRotatedImage22(_ data: Data) -> UIImage? {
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
    func getipthenprocessimage()
    {
       
       
       

        if let image = convertDataToRotatedImage22(self.dotVariable.allpdfimages[self.dotVariable.currentIndex])
        {
            //background
             let imageProcessor = ImageProcessor()
            var width = Int(image.cgImage!.width)
             var height =  Int(image.cgImage!.height)
             let margindown_value = self.dotVariable.margindown_value
             let marginright_value = self.dotVariable.marginright_value
             let onstract_value =  self.dotVariable.onstract_value
             let targetWidth = 1440
             let allpdfimages: [Data] = self.dotVariable.allpdfimages
             let currentIndex = self.dotVariable.currentIndex
             let languageFile = LanguageFile()
             let languageCode: String? = languageCode
             imageProcessor.clickAndCheckConnection( width: width, height: height, margindown_value: margindown_value, marginright_value: marginright_value, onstract_value: onstract_value, allpdfimages: allpdfimages, currentIndex: currentIndex, languageFile: languageFile, languageCode: languageCode) { processedImage,huiDuColour, whiteColour   in
                 if let image = processedImage , let huiDu = huiDuColour, let white = whiteColour{
                     self.dotVariable.globalImage = image
                     self.dotVariable.huiDuColour = huiDu
                     self.dotVariable.whiteColour =  white
                     DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                             self.splitdatapartbypart { dataChunks in
                                 print(dataChunks)
                                 self.dotVariable.dataChunks = dataChunks
                                 if !self.dotVariable.dataChunks.isEmpty
                                 {
                                     self.currentIndex = 0
                                     let chunkData = self.dotVariable.dataChunks[self.currentIndex]
                                   TCPIPCOnnectionManagerForPrint.shared.sendchunkdata(data: chunkData )
                                 }
                                 
                             
                     
                         }
                         
                         
                     }
                   
                     print(image)
                 } else {
                   print("error")
                 }
             }
             //background
        }
           
            
        

      
        
       
    }
    func processnextImage()
    {
        
        
       
    }
   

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
    //2025-10-05 ble withR by angenl=============
    func isConnectBLEWithR()
    {
        print("CCCCCC")
        self.showAngenlLoadingAlert()
        if let manager = self.angenlbleManagerDotWithR {
            if manager.isReadyToConnect {
                    self.AngenlprocessimageAndSend()
                } else {
                    
                    manager.startScanAndConnect()  // 👉 这里重新扫描连接
                }
                
            } else {
                // ✅ 第一次点击才会创建 manager
                self.angenlbleManagerDotWithR = AngenlBLEManagerWithR(targetName: self.getDotIpAddress)//"TD630-70A227(BLE)"
                self.BLEconnectAndSendWithR()
               
            }
        
    }
    func BLEconnectAndSendWithR()
    {
        self.angenlbleManagerDotWithR!.onReadyToSendR = {
            print("55555")
            self.AngenlprocessimageAndSend()
        }
        self.angenlbleManagerDotWithR!.onDisconnected = {
            print("111")
            self.dismissAngenlLoadingAlert()
            self.angenlbleManagerDotWithR!.disconnect()
            
            
        }
        self.angenlbleManagerDotWithR!.onFailed = {error in
            print("222")
            self.dismissAngenlLoadingAlert()
            self.angenlbleManagerDotWithR!.disconnect()
            
        }
        self.angenlbleManagerDotWithR!.onAllDataSent = {
            DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
                    print("333")
                    self.dismissAngenlLoadingAlert()
                    self.angenlbleManagerDotWithR!.disconnect()
                    
                }
        }
    }
    //====================================
  //2025-10-04 ble ZIP by angenl======================
    func isConnectZIPBLE()
    {
        print("bbbbbb")
        self.showAngenlLoadingAlert()
        if let manager = self.angenlbleManagerDot {
                if manager.isReadyToSend {
                    
                    self.AngenlprocessimageAndSend()
                } else {
                    
                    manager.startScanAndConnect()  // 👉 这里重新扫描连接
                }
                
            } else {
                // ✅ 第一次点击才会创建 manager
                self.angenlbleManagerDot = AngenlBLEManager(targetName: self.getDotIpAddress)//TD630-145390(BLE)    "TD630-145390(BLE)"
                self.BLEconnectAndSend()
               
            }
        
    }
    func BLEconnectAndSend()
    {
        self.angenlbleManagerDot!.onReadyToSend = {
            self.AngenlprocessimageAndSend()
        }
        self.angenlbleManagerDot!.onDisconnected = {
            print("111")
            self.dismissAngenlLoadingAlert()
            self.angenlbleManagerDot!.disconnect()
            
            
        }
        self.angenlbleManagerDot!.onFailed = {error in
            print("222")
            self.dismissAngenlLoadingAlert()
            self.angenlbleManagerDot!.disconnect()
            
        }
        self.angenlbleManagerDot!.onAllDataSent = {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    print("333")
                    self.dismissAngenlLoadingAlert()
                    self.angenlbleManagerDot!.disconnect()
                    
                }
        }
    }
    func AngenlprocessimageAndSend() {
        print("开始按顺序发送 \(self.dotVariable.allpdfimages.count) 张图片")
        
        let total = self.dotVariable.allpdfimages.count
        let copies = Int(self.getCopiesTextField.text!) ?? 1
        
        func processImage(at index: Int) {
            guard index < total else {
                print("🎉 所有图片发送完成")
                return
            }
            
            guard let image = convertDataToRotatedImage22(self.dotVariable.allpdfimages[index]) else {
                print("⚠️ 第 \(index + 1) 张图片转换失败，跳过")
                processImage(at: index + 1)
                return
            }
            
            let imageProcessor = ImageProcessor()
            let width = Int(image.cgImage!.width)
            let height = Int(image.cgImage!.height)
            
            imageProcessor.clickAndCheckConnection(
                width: width,
                height: height,
                margindown_value: self.dotVariable.margindown_value,
                marginright_value: self.dotVariable.marginright_value,
                onstract_value: self.dotVariable.onstract_value,
                allpdfimages: self.dotVariable.allpdfimages,
                currentIndex: index,
                languageFile: LanguageFile(),
                languageCode: self.languageCode
            ) { processedImage, huiDuColour, whiteColour in
                
                guard let image = processedImage,
                      let huiDu = huiDuColour,
                      let white = whiteColour else {
                    print("⚠️ 图像处理失败，跳过第 \(index + 1) 张")
                    processImage(at: index + 1)
                    return
                }
                
                self.dotVariable.globalImage = image
                self.dotVariable.huiDuColour = huiDu
                self.dotVariable.whiteColour = white
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.Angenlsplitdatapartbypart { dataChunks in
                        print("📦 第 \(index + 1) 张图片拆分 \(dataChunks.count) 包")
                        for _ in 0..<copies {
                            for chunk in dataChunks {
                                if let compressed = self.spliteZLibData(chunk) {
                                    //self.angenlbleManagerDot?.sendData(Data(compressed))
                                    self.angenlbleManagerDotWithR!.send(data: Data(compressed))
                                }
                            }
                        }
                        // ✅ 当前图片发送完后，再处理下一张
                        processImage(at: index + 1)
                    }
                }
            }
        }
        
        // 从第 0 张开始处理
        processImage(at: 0)
    }

    
    
    
//    func AngenlprocessimageAndSend()
//    {
//        
//        
//        print("lalalalalala")
//        let CopyPrint = Int(self.getCopiesTextField.text!)
//        for x in 0..<self.dotVariable.allpdfimages.count {
//            if let image = convertDataToRotatedImage22(self.dotVariable.allpdfimages[x])
//            {
//                //background
//                let imageProcessor = ImageProcessor()
//                var width = Int(image.cgImage!.width)
//                var height =  Int(image.cgImage!.height)
//                let margindown_value = self.dotVariable.margindown_value
//                let marginright_value = self.dotVariable.marginright_value
//                let onstract_value =  self.dotVariable.onstract_value
//                let targetWidth = 1440
//                let allpdfimages: [Data] = self.dotVariable.allpdfimages
//                let currentIndex = x //self.dotVariable.currentIndex
//                let languageFile = LanguageFile()
//                let languageCode: String? = languageCode
//                imageProcessor.clickAndCheckConnection( width: width, height: height, margindown_value: margindown_value, marginright_value: marginright_value, onstract_value: onstract_value, allpdfimages: allpdfimages, currentIndex: currentIndex, languageFile: languageFile, languageCode: languageCode) { processedImage,huiDuColour, whiteColour   in
//                    if let image = processedImage , let huiDu = huiDuColour, let white = whiteColour{
//                        self.dotVariable.globalImage = image
//                        self.dotVariable.huiDuColour = huiDu
//                        self.dotVariable.whiteColour =  white
//                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
//                            self.Angenlsplitdatapartbypart { dataChunks in
//                                //print(dataChunks)
//    //                            self.dotVariable.dataChunks = dataChunks
//    //                            if !self.dotVariable.dataChunks.isEmpty
//    //                            {
//                                    print("dataChunks.count")
//                                    print(currentIndex)
//                                for y in 0..<CopyPrint!{
//                                    for chunk in dataChunks {
//                                        //self.angenlbleManagerDot!.sendData(chunk) // 不压缩
//                                        if let compressed = self.spliteZLibData(chunk) {
//                                            let dataToSend = Data(compressed)//压缩
//                                            self.angenlbleManagerDot!.sendData(dataToSend)
//                                        }
//                                    }
//                                }
//    //                            }
//    //                            //WithR
//    //                            if !self.dotVariable.dataChunks.isEmpty
//    //                            {
//    //
//    //                                for chunk in dataChunks {
//    //                                    self.angenlbleManagerDotWithR!.send(data: chunk)  //不压缩
//    //
//    //                                }
//    //                            }
//                                
//                            }
//                            
//                            
//                        }
//                        
//                        print(image)
//                    } else {
//                        print("error")
//                    }
//                }
//                //background
//            }
//        }
//       
//    }
    func spliteZLibData(_ data: Data) -> Data? {
        let compressed = compressDataWithHeader(data)!
        let AddZlibCommandData = angenl_zip_command(compressed)
        return AddZlibCommandData
    }

    func angenl_zip_command(_ compressedDataY: Data) -> Data {
        let outputStreamSizeInBytesx = compressedDataY.count
        let highByte = UInt8((outputStreamSizeInBytesx >> 8) & 0xFF)
        let lowByte = UInt8(outputStreamSizeInBytesx & 0xFF)
        
        var xxY = 0
        let xxZ = 4
        
        // 创建目标数组
        var compressedDataX = [UInt8](repeating: 0, count: outputStreamSizeInBytesx + xxZ)
        
        // 前 128 个字节填充 0x00
//        for _ in 0..<128 {
//            compressedDataX[xxY] = 0x00
//            xxY += 1
//        }
        
        // 写入 "ANGENL"
        let header: [UInt8] = [0x1B, 0x5A] // 'ANGENL'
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


    func compressDataWithHeader(_ data: Data) -> Data? {
        guard data.count > 0 else { return Data() }
        
        let bufferSize = 1024
        var compressedData = Data()
        
        data.withUnsafeBytes { (rawBufferPointer: UnsafeRawBufferPointer) in
            guard let sourcePtr = rawBufferPointer.baseAddress?.assumingMemoryBound(to: UInt8.self) else { return }
            
            // 初始化 z_stream
            var stream = z_stream()
            stream.next_in = UnsafeMutablePointer<Bytef>(mutating: sourcePtr)
            stream.avail_in = uInt(data.count)
            
            // ⚠️ 这里是带 zlib header 的版本（windowBits = 15）
            deflateInit2_(&stream,
                          Z_DEFAULT_COMPRESSION,
                          Z_DEFLATED,
                          15,
                          8,
                          Z_DEFAULT_STRATEGY,
                          ZLIB_VERSION,
                          Int32(MemoryLayout<z_stream>.size))
            
            // 临时输出缓冲区
            var outBuffer = [UInt8](repeating: 0, count: bufferSize)
            
            repeat {
                // ✅ 正确的 Swift 写法
                outBuffer.withUnsafeMutableBytes { (outPtr: UnsafeMutableRawBufferPointer) in
                    guard let outBase = outPtr.baseAddress?.assumingMemoryBound(to: UInt8.self) else { return }
                    stream.next_out = outBase
                    stream.avail_out = uInt(bufferSize)
                    
                    deflate(&stream, Z_FINISH)
                    
                    let have = bufferSize - Int(stream.avail_out)
                    if have > 0 {
                        compressedData.append(outBase, count: have)
                    }
                }
            } while stream.avail_out == 0
            
            deflateEnd(&stream)
        }
        
        return compressedData
    }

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
  //=============================================

}
