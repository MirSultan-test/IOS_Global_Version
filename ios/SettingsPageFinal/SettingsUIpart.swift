//
//  SettingsUIpart.swift
//  Runner
//
//  Created by sang on 30/6/24.
//
import Foundation
import UIKit
import SPIndicator

extension BluetoothSettingsPageController{
    func uisetup()
    {
       
        DispatchQueue.main.async {
            self.setupScrollView()
            self.setupToolbar()
            self.addImageView()
            self.imageView.isHidden = true
            self.label.isHidden =  true
            self.showImage()
           
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.imageViewTapped))
            self.imageView.addGestureRecognizer(tapGesture)
            self.imageView.isUserInteractionEnabled = true
            self.checkDiffer()
            self.checkboxView.isHidden = true
            self.addStatusView()
            self.addPrinterNameView()
            self.addconstractview()
            self.addPrintButton()
            self.passwordTextField1111.delegate = self
            self.usernameTextField.delegate = self
        }

        //self.addconstractview()
       
    }
    func showLoadingAlert() {
        DispatchQueue.main.async {
            self.dismissLoadingAlert()
            let alertController = UIAlertController(title: self.languageFile.getSearchingPrinters(forLanguage: self.blevariable.languageCode!), message: "\n\n", preferredStyle: .alert)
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
            if let alertController = self.blevariable.alertController, alertController.isBeingPresented {
                alertController.dismiss(animated: true, completion: nil)
            }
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
        label.text = languageFile.getSettingsPage(forLanguage: self.blevariable.languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)
        let rightImage = UIImage(named: "image11")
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
    @objc func toolbarTapped() {
       
        self.dismiss(animated: true, completion: nil)
        }
    @objc func leftButtonTapped() {
       
        self.dismiss(animated: true, completion: nil)
    }

    @objc func rightButtonTapped() {
     
        self.dismiss(animated: true, completion: nil)
      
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
        if self.blevariable.currentIndex < self.blevariable.allpdfimages.count {
            if let image = convertDataToRotatedImage(self.blevariable.allpdfimages[self.blevariable.currentIndex]) {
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
        self.blevariable.currentIndex += 1
        if self.blevariable.currentIndex >= self.blevariable.allpdfimages.count {
            self.blevariable.currentIndex = 0
        }
        updateIndexLabel()
        showImage()
    }
  func updateIndexLabel() {
      let totalImages = self.blevariable.allpdfimages.count
      let currentIndexToShow = self.blevariable.currentIndex + 1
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
        differLabel.text = languageFile.get_coloreffect(forLanguage: self.blevariable.languageCode!)
        leftSubview.addSubview(differLabel)
        checkboxImageView.translatesAutoresizingMaskIntoConstraints = false
        checkboxImageView.image = UIImage(named:  self.blevariable.isChecked ? "approved" : "unchecked")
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
        plusLabel.text =  languageFile.get_plusPrinter(forLanguage: self.blevariable.languageCode!)
        rightSubview.addSubview(plusLabel)
        plusImageView.translatesAutoresizingMaskIntoConstraints = false
        plusImageView.image = UIImage(named: self.blevariable.isChecked_plus ? "approved" : "unchecked")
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
        self.blevariable.isChecked_plus.toggle()
        plusImageView.image = UIImage(named: self.blevariable.isChecked_plus ? "approved" : "unchecked")
    }
    @objc func checkboxViewTapped1() {
        self.blevariable.isChecked_plus.toggle()
        plusImageView.image = UIImage(named: self.blevariable.isChecked_plus ? "approved" : "unchecked")
    }
    @objc func checkboxViewTapped() {
        self.blevariable.isChecked.toggle()
        checkboxImageView.image = UIImage(named: self.blevariable.isChecked ? "approved" : "unchecked")
    }
        @objc func checkboxTapped() {
            self.blevariable.isChecked.toggle()
            checkboxImageView.image = UIImage(named: self.blevariable.isChecked ? "approved" : "unchecked")
        }
    func addStatusView() {
        statusView.translatesAutoresizingMaskIntoConstraints = false
        statusView.backgroundColor = UIColor.white
        statusView.layer.borderColor = UIColor.gray.cgColor
        statusView.layer.borderWidth = 0.0
        statusView.layer.cornerRadius = 10
        statusView.layer.masksToBounds = true
        scrollView.addSubview(statusView)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(statusViewTapped11))
        statusView.addGestureRecognizer(tapGesture)
        
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "bluetooth_image")
        statusView.addSubview(imageView)
        
        printerLabel.translatesAutoresizingMaskIntoConstraints = false
        printerLabel.textAlignment = .left
        printerLabel.textColor = UIColor.black
        printerLabel.text = languageFile.getconnectedBluetooth(forLanguage: self.blevariable.languageCode!)
        printerLabel.font = UIFont.systemFont(ofSize: 16.0)
        
        connectionStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        connectionStatusLabel.textAlignment = .right
        connectionStatusLabel.font = UIFont.systemFont(ofSize: 16.0)
        printerLabel.text = languageFile.getconnectedBluetooth(forLanguage: self.blevariable.languageCode!)
        
      
        statusView.addSubview(printerLabel)
        statusView.addSubview(connectionStatusLabel)
        
        updateConnectionStatus()
        
        self.blevariable.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateConnectionStatus), userInfo: nil, repeats: true)
        
        NSLayoutConstraint.activate([
            statusView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            statusView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            statusView.topAnchor.constraint(equalTo: checkboxView.bottomAnchor, constant: -280),
            statusView.heightAnchor.constraint(equalToConstant: 50),
            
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
    @objc func statusViewTapped11() {
        
        
            DispatchQueue.main.async {
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let secondController = storyboard.instantiateViewController(withIdentifier: "setting_search_bluetoothList") as! SettingsBluetoothListController
                secondController.languageCode = self.blevariable.languageCode
                secondController.allapidata = []
                self.present(secondController, animated: true, completion: nil)
            }
        
    }
    func addPrinterNameView(){
        printerNameView.translatesAutoresizingMaskIntoConstraints = false
         printerNameView.backgroundColor = UIColor.white
         printerNameView.layer.borderColor = UIColor.gray.cgColor
         printerNameView.layer.borderWidth = 0.0
         printerNameView.layer.cornerRadius = 10
         printerNameView.layer.masksToBounds = true
         scrollView.addSubview(printerNameView)
         let imageView = UIImageView()
         imageView.translatesAutoresizingMaskIntoConstraints = false
         imageView.contentMode = .scaleAspectFit
         imageView.image = UIImage(named: "Group 1") // Replace with your actual image name
         printerNameView.addSubview(imageView)
        printerNameLabel.translatesAutoresizingMaskIntoConstraints = false
        printerNameLabel.textAlignment = .left
        printerNameLabel.textColor = UIColor.black
        printerNameLabel.font = UIFont.systemFont(ofSize: 16.0)
        printerNameLabel.text = languageFile.getssetprinterwifi(forLanguage: self.blevariable.languageCode!)
         printerNameView.addSubview(printerNameLabel)
         NSLayoutConstraint.activate([
             printerNameView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
             printerNameView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
             printerNameView.topAnchor.constraint(equalTo: statusView.bottomAnchor, constant: 10),
             printerNameView.heightAnchor.constraint(equalToConstant: 50),
             
             imageView.leadingAnchor.constraint(equalTo: printerNameView.leadingAnchor, constant: 10),
             imageView.centerYAnchor.constraint(equalTo: printerNameView.centerYAnchor),
             imageView.widthAnchor.constraint(equalToConstant: 25),
             imageView.heightAnchor.constraint(equalToConstant: 25),
             
             printerNameLabel.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 10),
             printerNameLabel.centerYAnchor.constraint(equalTo: printerNameView.centerYAnchor),
             
             
         ])
    }
    

    func addconstractview() {
        contractView.translatesAutoresizingMaskIntoConstraints = false
        contractView.backgroundColor = UIColor(hex: "#E0E8EC")
        contractView.layer.borderColor = UIColor.gray.cgColor
        contractView.layer.borderWidth = 0.0
        contractView.layer.cornerRadius = 10
        contractView.layer.masksToBounds = true
        scrollView.addSubview(contractView)
        

        NSLayoutConstraint.activate([
            contractView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            contractView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            contractView.topAnchor.constraint(equalTo: printerNameView.bottomAnchor, constant: 20),
            contractView.heightAnchor.constraint(equalToConstant: 150),
        ])

        // Add usernameView and passwordView to contractView
        let usernameView = UIView()
        usernameView.backgroundColor = UIColor.white
        usernameView.layer.borderColor = UIColor.gray.cgColor
        usernameView.layer.borderWidth = 0.0
        usernameView.layer.cornerRadius = 10
        usernameView.layer.masksToBounds = true
        usernameView.translatesAutoresizingMaskIntoConstraints = false
        contractView.addSubview(usernameView)

        let passwordView = UIView()
        passwordView.backgroundColor = UIColor.white
        passwordView.layer.borderColor = UIColor.gray.cgColor
        passwordView.layer.borderWidth = 0.0
        passwordView.layer.cornerRadius = 10
        passwordView.layer.masksToBounds = true
        passwordView.translatesAutoresizingMaskIntoConstraints = false
        contractView.addSubview(passwordView)

        // Set constraints for usernameView
        NSLayoutConstraint.activate([
            usernameView.leadingAnchor.constraint(equalTo: contractView.leadingAnchor, constant: 18),
            usernameView.trailingAnchor.constraint(equalTo: contractView.trailingAnchor, constant: -18),
            usernameView.topAnchor.constraint(equalTo: contractView.topAnchor, constant: 20),
            usernameView.heightAnchor.constraint(equalToConstant: 50) // Adjust height as needed
        ])

        // Set constraints for passwordView
        NSLayoutConstraint.activate([
            passwordView.leadingAnchor.constraint(equalTo: contractView.leadingAnchor, constant: 18),
            passwordView.trailingAnchor.constraint(equalTo: contractView.trailingAnchor, constant: -18),
            passwordView.topAnchor.constraint(equalTo: usernameView.bottomAnchor, constant: 10),
            passwordView.heightAnchor.constraint(equalToConstant: 50) // Adjust height as needed
        ])

        // Add text field to usernameView
       
        usernameTextField.translatesAutoresizingMaskIntoConstraints = false
        usernameTextField.placeholder = languageFile.getWifiNamedddd(forLanguage: self.blevariable.languageCode!)
        usernameTextField.layer.borderColor = UIColor.gray.cgColor
        usernameTextField.layer.borderWidth = 0.0
        usernameTextField.layer.cornerRadius = 5.0
        usernameTextField.textColor = UIColor.black
        usernameTextField.font = UIFont.systemFont(ofSize: 14)
        usernameTextField.textAlignment = .left
        usernameView.addSubview(usernameTextField)

        // Set constraints for usernameTextField
        NSLayoutConstraint.activate([
            usernameTextField.leadingAnchor.constraint(equalTo: usernameView.leadingAnchor, constant: 10),
            usernameTextField.trailingAnchor.constraint(equalTo: usernameView.trailingAnchor, constant: -10),
            usernameTextField.topAnchor.constraint(equalTo: usernameView.topAnchor, constant: 10),
            usernameTextField.bottomAnchor.constraint(equalTo: usernameView.bottomAnchor, constant: -10)
        ])

        // Add password text field and show password button to passwordView
        let showPasswordButton = UIButton(type: .custom)
        passwordTextField1111.translatesAutoresizingMaskIntoConstraints = false
        showPasswordButton.translatesAutoresizingMaskIntoConstraints = false
        passwordView.addSubview(passwordTextField1111)
        passwordView.addSubview(showPasswordButton)

        // Configure passwordTextField
        passwordTextField1111.placeholder = languageFile.getPasswordPage(forLanguage: self.blevariable.languageCode!)
        passwordTextField1111.isSecureTextEntry = true
        passwordTextField1111.layer.borderColor = UIColor.gray.cgColor
        passwordTextField1111.layer.borderWidth = 0.0
        passwordTextField1111.layer.cornerRadius = 5.0
        passwordTextField1111.textColor = UIColor.black
        passwordTextField1111.font = UIFont.systemFont(ofSize: 14)
        passwordTextField1111.textAlignment = .left

        // Configure showPasswordButton
        showPasswordButton.setImage(UIImage(systemName: "eye.fill"), for: .normal)
        showPasswordButton.tintColor = .gray
        showPasswordButton.addTarget(self, action: #selector(togglePasswordVisibility(_:)), for: .touchUpInside)

        // Set constraints for passwordTextField
        NSLayoutConstraint.activate([
            passwordTextField1111.leadingAnchor.constraint(equalTo: passwordView.leadingAnchor, constant: 10),
            passwordTextField1111.trailingAnchor.constraint(equalTo: showPasswordButton.leadingAnchor, constant: -10),
            passwordTextField1111.topAnchor.constraint(equalTo: passwordView.topAnchor, constant: 10),
            passwordTextField1111.bottomAnchor.constraint(equalTo: passwordView.bottomAnchor, constant: -10)
        ])

        // Set constraints for showPasswordButton
        NSLayoutConstraint.activate([
            showPasswordButton.trailingAnchor.constraint(equalTo: passwordView.trailingAnchor, constant: -10),
            showPasswordButton.centerYAnchor.constraint(equalTo: passwordView.centerYAnchor),
            showPasswordButton.widthAnchor.constraint(equalToConstant: 20),
            showPasswordButton.heightAnchor.constraint(equalToConstant: 20)
        ])
    }

  
    @objc func togglePasswordVisibility(_ sender: UIButton) {
        passwordTextField1111.isSecureTextEntry.toggle()
        let imageName = passwordTextField1111.isSecureTextEntry ? "eye.fill" : "eye.slash.fill"
        showPasswordButton.setImage(UIImage(systemName: imageName), for: .normal)
       
    }
    func addPrintButton() {
        let buttonColor = UIColor(hex: self.blevariable.hexColor)
       
        printButton.translatesAutoresizingMaskIntoConstraints = false
        printButton.setTitle("\(languageFile.getsetttttttt(forLanguage: self.blevariable.languageCode!))", for: .normal)
        printButton.backgroundColor = buttonColor
        printButton.setTitleColor(UIColor.white, for: .normal)
        printButton.layer.cornerRadius = 10.0
        printButton.addTarget(self, action: #selector(printButtonTapped), for: .touchUpInside)
        scrollView.addSubview(printButton)
        NSLayoutConstraint.activate([
            printButton.widthAnchor.constraint(equalToConstant: 120), // Set width to 120
                   printButton.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor), // Center horizontally
                   printButton.topAnchor.constraint(equalTo: contractView.bottomAnchor, constant: 10), // Place below contractView with 10 points spacing
                   printButton.heightAnchor.constraint(equalToConstant: 50), //
        ])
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
    @objc func printButtonTapped(){
        view.endEditing(true)
        if let password = passwordTextField1111.text, !password.isEmpty,
           let wifiName = usernameTextField.text, !wifiName.isEmpty
        {
            let alert = UIAlertController(title: languageFile.getConfirmation(forLanguage: self.blevariable.languageCode!), message: "\(languageFile.settngsconfirmation(forLanguage: self.blevariable.languageCode!)) \n .", preferredStyle: .alert)
            
            alert.addAction(UIAlertAction(title: languageFile.getConfirmation_ok(forLanguage: self.blevariable.languageCode!), style: .default, handler: { action in
                switch action.style{
                    case .default:
                    let key = "myTextKeysettings"
                    self.blevariable.selectedOption = wifiName
                    print("KKKKKK")
                    self.disconnectFromPeripheral()
                    self.startScanning()
                    
                    
                     

                  
                    print("default")
                    case .cancel:
                  //  /Users/;tht/Documents/FlutterDev/Projects/grozziie_app/ios/LabelPrintWithFullFunction/ImageTempdata.swift
                    print("cancel")
                    case .destructive:
                    
                    print("destructive")
                    
                    
                }
            }))
            alert.addAction(UIAlertAction(title: languageFile.getConfirmation_No(forLanguage: self.blevariable.languageCode!), style: .default, handler: { action in
                switch action.style{
                    case .default:
                    print("default")
                    
                    
                    case .cancel:
                    print("cancel")
                    
                    case .destructive:
                    print("destructive")
                    
                }
            }))
            self.present(alert, animated: true, completion: nil)
            
        }
        else {
            //
            let phrase2 = "Please enter password. Password is empty."
            SPIndicator.present(title: self.languageFile.getFailed(forLanguage: self.blevariable.languageCode!), message: self.languageFile.getWaringnnnnnnn(forLanguage: self.blevariable.languageCode!,phrase: phrase2), preset: .error, from: .bottom)
            //
        }
    
       
     
    }
 
}
