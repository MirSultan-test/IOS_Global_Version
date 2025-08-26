//
//  saveUI.swift
//  Runner
//
//  Created by sang on 17/7/24.
//

import Foundation
import UIKit
import SPIndicator


extension SaveLocallyViewController{
    func ui()
    {
        self.setupScrollView()
        self.setupToolbar()
        self.addconstractview()
        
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
        label.text = languageFile.getInputPrinter(forLanguage: languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)
        let rightImage = UIImage(named: "arifull")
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
        let dotDeviceListController = DotDeviceListController()
        dotDeviceListController.deviceListVeriable.languageCode = languageCode
                navigationController?.pushViewController(dotDeviceListController, animated: true)
        }
    @objc func leftButtonTapped() {
        let device2 = DeviceListVeriable.DeviceInfo(
            wifiName: "Grozziie",
            wifiUUID: "WifiUUId",
            wifiID: "ID2",
            ipAddress: "ffff",
            macAddress: "00:11:22:33:44:66",
            deviceModel: "Grozziie"
        )
      
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let secondController = storyboard.instantiateViewController(withIdentifier: "dot_device222") as! DotDeviceListController
       
        secondController.deviceListVeriable.languageCode = "self.languageCode"
        dismiss()
       
      self.present(secondController, animated: true, completion: nil)
       
        
    }
    func dismiss()
    {
       
        self.dismiss(animated: true, completion: nil)
    }
    @objc func rightButtonTapped() {
        let device2 = DeviceListVeriable.DeviceInfo(
            wifiName: "Grozziie",
            wifiUUID: "WifiUUId",
            wifiID: "ID2",
            ipAddress: usernameTextField.text!,
            macAddress: "00:11:22:33:44:66",
            deviceModel: "Grozziie"
        )
    //    s//elf.deviceListVeriable.deviceList.append(device2)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let secondController = storyboard.instantiateViewController(withIdentifier: "dot_device") as! DotDeviceListController
       
        secondController.deviceListVeriable.languageCode = "JJJJJJJ"
       
      self.present(secondController, animated: true, completion: nil)
        self.dismiss()
    }
    func addconstractview() {
        // Set up contractView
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
            contractView.topAnchor.constraint(equalTo: view.topAnchor, constant: 100),
            contractView.heightAnchor.constraint(equalToConstant: 200),
        ])

        // Add label to contractView
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = languageFile.inputInterface(forLanguage: self.languageCode!)
        label.textColor = .black
        contractView.addSubview(label)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: contractView.leadingAnchor, constant: 18),
            label.trailingAnchor.constraint(equalTo: contractView.trailingAnchor, constant: -18),
            label.topAnchor.constraint(equalTo: contractView.topAnchor, constant: 10),
            label.heightAnchor.constraint(equalToConstant: 35)
        ])

        // Set up usernameView
        let usernameView = UIView()
        usernameView.backgroundColor = UIColor.white
        usernameView.layer.borderColor = UIColor.gray.cgColor
        usernameView.layer.borderWidth = 0.0
        usernameView.layer.cornerRadius = 10
        usernameView.layer.masksToBounds = true
        usernameView.translatesAutoresizingMaskIntoConstraints = false
        contractView.addSubview(usernameView)

        NSLayoutConstraint.activate([
            usernameView.leadingAnchor.constraint(equalTo: contractView.leadingAnchor, constant: 18),
            usernameView.trailingAnchor.constraint(equalTo: contractView.trailingAnchor, constant: -18),
            usernameView.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 10),
            usernameView.heightAnchor.constraint(equalToConstant: 50)
        ])

        // Add usernameTextField to usernameView
       // let usernameTextField = UITextField()
        usernameTextField.translatesAutoresizingMaskIntoConstraints = false
        usernameTextField.placeholder = languageFile.getIPAddress(forLanguage: self.languageCode!)
        usernameTextField.layer.borderColor = UIColor.gray.cgColor
        usernameTextField.layer.borderWidth = 0.0
        usernameTextField.layer.cornerRadius = 5.0
        usernameTextField.textColor = UIColor.black
        usernameTextField.font = UIFont.systemFont(ofSize: 14)
        usernameTextField.textAlignment = .left
        usernameView.addSubview(usernameTextField)

        NSLayoutConstraint.activate([
            usernameTextField.leadingAnchor.constraint(equalTo: usernameView.leadingAnchor, constant: 10),
            usernameTextField.trailingAnchor.constraint(equalTo: usernameView.trailingAnchor, constant: -10),
            usernameTextField.topAnchor.constraint(equalTo: usernameView.topAnchor, constant: 10),
            usernameTextField.bottomAnchor.constraint(equalTo: usernameView.bottomAnchor, constant: -10)
        ])

        // Set up passwordView
        
        let buttonColor = UIColor(hex: "#004368")
        var printButton = UIButton(type: .system)
        printButton.translatesAutoresizingMaskIntoConstraints = false
        printButton.setTitle("\(languageFile.confirmation_set(forLanguage: self.languageCode!))", for: .normal)
        printButton.backgroundColor = buttonColor
        printButton.setTitleColor(UIColor.white, for: .normal)
        printButton.layer.cornerRadius = 10.0
        printButton.addTarget(self, action: #selector(printButtonTapped), for: .touchUpInside)
        contractView.addSubview(printButton)
        
        NSLayoutConstraint.activate([
            printButton.leadingAnchor.constraint(equalTo: contractView.leadingAnchor, constant: 18),
               printButton.trailingAnchor.constraint(equalTo: contractView.trailingAnchor, constant: -18),
               printButton.topAnchor.constraint(equalTo: usernameView.bottomAnchor, constant: 20),
               printButton.heightAnchor.constraint(equalToConstant: 50)
           ])
      

      
    }

    @objc func printButtonTapped()
    {
        view.endEditing(true)
        if let password = usernameTextField.text, !password.isEmpty
        {
            
             let key = "myTextKeydot"
             saveTextToUserDefaults(text: "Grozziie", key: key)
             let deviceuuid_key = "deviceuuiddot"

             // Save the text
             saveTextToUserDefaults(text: password, key: deviceuuid_key)
             let device2 = DeviceListVeriable.DeviceInfo(
                 wifiName: "Grozziie",
                 wifiUUID: "WifiUUId",
                 wifiID: "ID2",
                 ipAddress: usernameTextField.text!,
                 macAddress: "00:11:22:33:44:66",
                 deviceModel: "Grozziie"
             )
             saveTextToUserDefaults(text: "password", key: "saevdatainputmanully")
             saveTextToUserDefaults(text: "true", key: "hasOperationBeenPerformed")
             
            self.dismiss(animated: true, completion: nil)
        
        }
        else {
            let phrase2 = "Please enter password. Password is empty."
            SPIndicator.present(title: self.languageFile.getFailed(forLanguage: self.languageCode!), message: self.languageFile.getWaringnnnnnnn(forLanguage: self.languageCode!,phrase: phrase2), preset: .error, from: .bottom)
        }
    }

}
