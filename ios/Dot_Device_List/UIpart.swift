//
////
////  UIpart.swift
////  Runner
////
////  Created by sang on 30/6/24.
////
//
//import Foundation
//import UIKit
//import SPIndicator
//
//extension DotDeviceListController {
//    func uipartsetup()
//    {
//        self.setupScrollView()
//        self.setupToolbar()
//    
//       
//        tableView.dataSource = self
//        tableView.delegate = self
//        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
//        view.addSubview(tableView)
//        tableView.translatesAutoresizingMaskIntoConstraints = false
//        NSLayoutConstraint.activate([
//            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
//            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
//            tableView.heightAnchor.constraint(equalTo: view.heightAnchor),
//            tableView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            tableView.topAnchor.constraint(equalTo: view.topAnchor, constant: 60 + 50),
//            tableView.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -120),
//        ])
//        view.backgroundColor = .white
//        tableView.backgroundColor = .white
//        
//    }
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        tableView.cellForRow(at: indexPath)?.backgroundColor = .white
//        selectedIndexPaths.insert(indexPath)
//        let peripheral_selected = self.deviceListVeriable.deviceList[indexPath.row]
//         let devicename = peripheral_selected.deviceModel
//            let devicenamfe = peripheral_selected.deviceModel
//        presentedAlert = UIAlertController(title: languageFile.getConfirmation(forLanguage: self.deviceListVeriable.languageCode!), message: "\(languageFile.getConfirmation_message(forLanguage: self.deviceListVeriable.languageCode!)) \n \(devicenamfe).", preferredStyle: .alert)
//        self.presentedAlert!.addAction(UIAlertAction(title: languageFile.getConfirmation_ok(forLanguage: self.deviceListVeriable.languageCode!), style: .default, handler: { action in
//                switch action.style{
//                    case .default:
//                    let devicenamfe = peripheral_selected.deviceModel ?? "Unknown"
//                    let textToSave = devicenamfe
//                    let key = "myTextKeydot"
//                    saveTextToUserDefaults(text: textToSave, key: key)
//                   
//                    let deviceuuid = peripheral_selected.ipAddress ?? "Unknown"
//                    let deviceuuid_string = deviceuuid
//                    let deviceuuid_key = "deviceuuiddot"
//                    self.deleteTextFromUserDefaults(key: "saevdatainputmanully")
//                    self.deviceListVeriable.deviceList.removeAll()
//                    deleteKeyFromUserDefaults(key : "saevdatainputmanully")
//                    // Save the text
//                    saveTextToUserDefaults(text: deviceuuid_string, key: deviceuuid_key)
//                    saveTextToUserDefaults(text: textToSave, key: "secondname")
//                    self.delegate?.didDismissDotDeviceListController()
//                    self.dismiss(animated: true, completion: nil)
//                   
//                    case .cancel:
//                    
//                    print("cancel")
//                    case .destructive:
//                    
//                    print("destructive")
//                    
//                    
//                }
//            }))
//        self.presentedAlert!.addAction(UIAlertAction(title: languageFile.getConfirmation_No(forLanguage: self.deviceListVeriable.languageCode!), style: .default, handler: { action in
//                switch action.style{
//                    case .default:
//                    print("default")
//                    
//                    
//                    case .cancel:
//                    print("cancel")
//                    
//                    case .destructive:
//                    print("destructive")
//                    
//                }
//            }))
//       self.present(presentedAlert!, animated: true, completion: nil)
//        tableView.reloadData()
//        tableView.cellForRow(at: indexPath)?.backgroundColor = .white
//    }
//    
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return self.deviceListVeriable.deviceList.count
//    }
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//            return 120.0
//        }
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        
//         let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
//         cell.contentView.subviews.forEach { $0.removeFromSuperview() }
//         let peripheral = self.deviceListVeriable.deviceList[indexPath.row]
//         let name: String = peripheral.deviceModel
//         let uuid: String = peripheral.ipAddress
//         cell.backgroundColor = .white
//         let label = UILabel(frame: CGRect(x: 10, y: 10, width: 200, height: 80))
//         label.text = "\(name)\n\(uuid)"
//         label.numberOfLines = 2
//         cell.contentView.addSubview(label)
//         label.textColor = UIColor.black
//         let margin: CGFloat = 25
//         let imageView = UIImageView(frame: CGRect(x: cell.contentView.frame.width - 60,
//                                                   y: margin,
//                                                   width: 50,
//                                                   height: cell.contentView.frame.height - 2 * margin))
//         imageView.contentMode = .scaleAspectFit
//         imageView.image = UIImage(named: "click")
//         cell.contentView.addSubview(imageView)
//         cell.backgroundColor = selectedIndexPaths.contains(indexPath) ? .white : .clear
//         return cell
//         
//    }
//    
//    func setupScrollView() {
//        view.addSubview(scrollView)
//        NSLayoutConstraint.activate([
//            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
//         scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
//        ])
//        scrollView.delegate = self
//        scrollView.isScrollEnabled = true
//        scrollView.showsVerticalScrollIndicator = true
//       scrollView.showsHorizontalScrollIndicator = false
//       scrollView.contentSize = view.bounds.size
//    }
//    @objc func statusViewTapped()
//    {
//        deleteKeyFromUserDefaults(key : "saevdatainputmanully")
//        self.deviceListVeriable.deviceList.removeAll()
//        checkTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
//          // print("KKKKKK")
//            self?.performOperationIfNeeded()
//                }
//        print("AAAAAAAAA")
//        DispatchQueue.main.async {
//            let storyboard = UIStoryboard(name: "Main", bundle: nil)
//            let secondController = storyboard.instantiateViewController(withIdentifier: "save") as! SaveLocallyViewController
//           
//           
//            secondController.languageCode = self.deviceListVeriable.languageCode
//            
//           
//          self.present(secondController, animated: true, completion: nil)
//            
//        }
//        print("KKKKKK")
//    }
//    func setupToolbar() {
//        let toolbar = UIToolbar()
//        toolbar.translatesAutoresizingMaskIntoConstraints = false
//        view.addSubview(toolbar)
//       // let toolbarTapGesture = UITapGestureRecognizer(target: self, action: #selector(toolbarTapped))
//        //toolbar.addGestureRecognizer(toolbarTapGesture)
//        toolbar.backgroundColor = UIColor.white
//        
//        // Left button
//        let leftImage = UIImage(named: "image1")?.withRenderingMode(.alwaysOriginal)
//        let leftButton = UIBarButtonItem(image: leftImage, style: .plain, target: self, action: #selector(leftButtonTapped))
//        
//        // Flexible space
//        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
//        
//        // Center label
//        let label = UILabel()
//        label.text = languageFile.dotdevicelist(forLanguage: self.deviceListVeriable.languageCode!)
//        label.textColor = UIColor.black
//        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
//        let labelButton = UIBarButtonItem(customView: label)
//        
//        // Function to create a 20x20 button
//        func createButton(imageName: String, action: Selector) -> UIBarButtonItem {
//            let image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
//            let button = UIButton(type: .custom)
//            button.setImage(image, for: .normal)
//            
//            button.frame = CGRect(x: 0, y: 0, width: 30, height: 60)
//            button.widthAnchor.constraint(equalToConstant: 20).isActive = true
//            button.heightAnchor.constraint(equalToConstant: 20).isActive = true
//            button.addTarget(self, action: action, for: .touchUpInside)
//            return UIBarButtonItem(customView: button)
//        }
//      
//        
//        func createButtontforinput(imageName: String, action: Selector) -> UIBarButtonItem {
//            let containerView = UIView()
//            //containerView.backgroundColor = UIColor.red
//            containerView.frame = CGRect(x: 0, y: 0, width: 50, height: 60)
//            let tapGesture = UITapGestureRecognizer(target: self, action: action)
//            containerView.addGestureRecognizer(tapGesture)
//            let image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
//            let button = UIButton(type: .custom)
//            button.setImage(image, for: .normal)
//            button.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
//            button.center = CGPoint(x: containerView.bounds.width / 2, y: containerView.bounds.height / 2)
//            button.addTarget(self, action: action, for: .touchDown)
//            containerView.addSubview(button)
//            return UIBarButtonItem(customView: containerView)
//        }
//        func createButtontestforrefresing(imageName: String, action: Selector) -> UIBarButtonItem {
//            let containerView = UIView()
//           // containerView.backgroundColor = UIColor.blue
//            containerView.frame = CGRect(x: 0, y: 0, width: 50, height: 60)
//            let tapGesture = UITapGestureRecognizer(target: self, action: action)
//            containerView.addGestureRecognizer(tapGesture)
//            let image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
//            let button = UIButton(type: .custom)
//            button.setImage(image, for: .normal)
//            button.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
//            button.center = CGPoint(x: containerView.bounds.width / 2, y: containerView.bounds.height / 2)
//            button.addTarget(self, action: action, for: .touchDown)
//            containerView.addSubview(button)
//            return UIBarButtonItem(customView: containerView)
//        }
//
//        // Right buttons
//        
//        let rightButton1 = createButtontforinput(imageName: "wifiedit", action: #selector(rightButton1Tapped))
//        let rightButton3 = createButtontestforrefresing(imageName: "Group", action: #selector(rightButtonTapped))
//        
//        // Fixed space between right buttons
//        let fixedSpace = UIBarButtonItem(barButtonSystemItem: .fixedSpace, target: nil, action: nil)
//        fixedSpace.width = 10 // Adjust this value to set the desired space
//        
//        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace,rightButton1, fixedSpace, rightButton3], animated: false)
//        
//        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true
//        NSLayoutConstraint.activate([
//            toolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
//            toolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
//            toolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
//            toolbar.heightAnchor.constraint(equalToConstant: 50)
//        ])
//    }
//    
//    @objc func rightButton1Tapped(){
//        deleteKeyFromUserDefaults(key : "saevdatainputmanully")
//        self.deviceListVeriable.deviceList.removeAll()
//        checkTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
//          // print("KKKKKK")
//            self?.performOperationIfNeeded()
//                }
//      
//        DispatchQueue.main.async {
//            let storyboard = UIStoryboard(name: "Main", bundle: nil)
//            let secondController = storyboard.instantiateViewController(withIdentifier: "save") as! SaveLocallyViewController
//           
//            secondController.languageCode = self.deviceListVeriable.languageCode
//            
//           
//          self.present(secondController, animated: true, completion: nil)
//            
//        }
//       
//        
//    }
//    
//    func setupToolbar1() {
//        toolbar.translatesAutoresizingMaskIntoConstraints = false
//        view.addSubview(toolbar)
//        
//       
//        
//        let leftImage = UIImage(named: "image1")
//        let leftButton = UIBarButtonItem(image: leftImage, style: .plain, target: self, action: #selector(leftButtonTapped))
//        
//        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
//        
//        let languageFile = LanguageFile()
//        let label = UILabel()
//        label.text = languageFile.dotdevicelist(forLanguage: self.deviceListVeriable.languageCode!)
//        label.textColor = UIColor.black
//        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
//        let labelButton = UIBarButtonItem(customView: label)
//        
//        let rightImage1 = UIImage(named: "Group")
//        let rightButton1 = createCustomBarButtonItem(with: rightImage1!, action: #selector(rightButtonTapped))
//        
//        let rightImage2 = UIImage(named: "Group 261")
//        let rightButton2 = createCustomBarButtonItem(with: rightImage2!, action: #selector(anotherRightButtonTapped))
//        
//        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace, rightButton2, rightButton1], animated: false)
//        
//        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true
//        toolbar.backgroundColor = UIColor.white
//        
//        NSLayoutConstraint.activate([
//            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//            toolbar.topAnchor.constraint(equalTo: view.topAnchor),
//        ])
//    }
//
//    func createCustomBarButtonItem(with image: UIImage, action: Selector) -> UIBarButtonItem {
//        let button = UIButton(type: .custom)
//        button.setImage(image, for: .normal)
//        button.addTarget(self, action: action, for: .touchUpInside)
//        button.widthAnchor.constraint(equalToConstant: 16).isActive = true
//        button.heightAnchor.constraint(equalToConstant: 16).isActive = true
//        return UIBarButtonItem(customView: button)
//    }
//
//    @objc func anotherRightButtonTapped() {
//        // Handle the second right button tap
//    }
//
//    
//    @objc func leftButtonTapped() {
//        self.checking  = 0
//        self.empty_count = 0
//        self.selectedIndexPaths.removeAll()
//        self.deviceListVeriable.deviceList.removeAll()
//        self.deleteTextFromUserDefaults(key: "saevdatainputmanully")
//        delegate?.didDismissDotDeviceListController()
//        dismisscreen()
//    }
//    @objc func rightButtonTapped() {
//        self.empty_count = 0
//        
//        checkTimer?.invalidate()
//                    checkTimer = nil
//         self.deleteTextFromUserDefaults(key: "saevdatainputmanully")
//         self.deviceListVeriable.deviceList.removeAll()
//         if let ipAddress = networkUtility.getIPAddress() {
//             DispatchQueue.main.async {
//                 self.deviceListVeriable.deviceList.removeAll()
//                 self.tableView.reloadData()
//               
//             }
//             self.checking  = 0
//             self.showLoadingAlert()
//            
//             networkUtility.generateIPList(ipaddress: ipAddress) { ipList in
//                 self.deviceListVeriable.checkingapilist = ipList
//                 print("IP Address: \(self.deviceListVeriable.checkingapilist)")
//                 
//                 let ipList = self.deviceListVeriable.checkingapilist
//                 let deviceListManager = DeviceListManager(ipList: ipList)
//                 deviceListManager.checkAllConnections(port: 9100, timeout: 0.1) { connectedIPs in
//                     if connectedIPs.isEmpty
//                     {
//                        print("Empty")
//                         //self.dismissloading()
//                     }
//                     else {
//                         print("Connected IPs: \(connectedIPs)")
//                         var connectedIPs: [String] = connectedIPs
//                        self.connectToIPAddresses(ips: connectedIPs)
//                     }
//                     
//                 }
//
//             }
//         } else {
//             print("Could not retrieve IP address")
//             self.dismissloading()
//         }
//         SPIndicator.present(title: languageFile.getRefreshing(forLanguage: self.deviceListVeriable.languageCode!), message: languageFile.getRefreshing_message(forLanguage: self.deviceListVeriable.languageCode!), preset: .done, from: .bottom)
//         
//    }
//    
//    
//    func showLoadingAlert() {
//        DispatchQueue.main.async {
//            self.dismissLoadingAlert()
//            let alertController = UIAlertController(title: self.languageFile.getSearchingPrinters(forLanguage: self.deviceListVeriable.languageCode!), message: "\n\n", preferredStyle: .alert)
//                    let indicator = UIActivityIndicatorView(style: .medium)
//                    indicator.center = CGPoint(x: 135.0, y: 65.5)
//                    indicator.color = .gray
//                    indicator.startAnimating()
//                    alertController.view.addSubview(indicator)
//            self.present(alertController, animated: true, completion: nil)
//        }
//    }
//    func dismissLoadingAlert() {
//        DispatchQueue.main.async {
//            if let alertController = self.deviceListVeriable.alertController, alertController.isBeingPresented {
//                alertController.dismiss(animated: true, completion: nil)
//            }
//        }
//    }
//    func dismissloading(){
//       
//        DispatchQueue.main.async {
//              if let presentedViewController = self.presentedViewController as? UIAlertController {
//                  if presentedViewController == self.presentedAlert {
//                      // This is the alert we are about to present, so we do nothing
//                      return
//                  }
//                  else{
//                      // Otherwise, dismiss the alert
//                      presentedViewController.dismiss(animated: true, completion: nil)
//                  }
//                  
//              }
//          }
//    }
//    //
//    func dismissloading22(){
//        DispatchQueue.main.async {
//            if let presentedViewController = self.presentedViewController {
//                if presentedViewController.isKind(of: UIAlertController.self) {
//                  
//                    presentedViewController.dismiss(animated: true, completion: nil)
//                }
//            }
//        }
//    }
//    //
//    
//    
//}

//
//  UIpart.swift
//  Runner
//
//  Created by sang on 30/6/24.
//

import Foundation
import UIKit
import SPIndicator

extension DotDeviceListController {
    func uipartsetup()
    {
        self.setupScrollView()
        self.setupToolbar()
    
       
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            tableView.heightAnchor.constraint(equalTo: view.heightAnchor),
            tableView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tableView.topAnchor.constraint(equalTo: view.topAnchor, constant: 60 + 50),
            tableView.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -120),
        ])
        view.backgroundColor = .white
        tableView.backgroundColor = .white
        
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.cellForRow(at: indexPath)?.backgroundColor = .white
        selectedIndexPaths.insert(indexPath)
        let peripheral_selected = self.deviceListVeriable.deviceList[indexPath.row]
         let devicename = peripheral_selected.deviceModel
            let devicenamfe = peripheral_selected.deviceModel
        presentedAlert = UIAlertController(title: languageFile.getConfirmation(forLanguage: self.deviceListVeriable.languageCode!), message: "\(languageFile.getConfirmation_message(forLanguage: self.deviceListVeriable.languageCode!)) \n \(devicenamfe).", preferredStyle: .alert)
        self.presentedAlert!.addAction(UIAlertAction(title: languageFile.getConfirmation_ok(forLanguage: self.deviceListVeriable.languageCode!), style: .default, handler: { action in
                switch action.style{
                    case .default:
                    let devicenamfe = peripheral_selected.deviceModel ?? "Unknown"
                    let textToSave = devicenamfe
                    let key = "myTextKeydot"
                    saveTextToUserDefaults(text: textToSave, key: key)
                   
                    let deviceuuid = peripheral_selected.ipAddress ?? "Unknown"
                    let deviceuuid_string = deviceuuid
                    let deviceuuid_key = "deviceuuiddot"
                    self.deleteTextFromUserDefaults(key: "saevdatainputmanully")
                    self.deviceListVeriable.deviceList.removeAll()
                    deleteKeyFromUserDefaults(key : "saevdatainputmanully")
                    // Save the text
                    saveTextToUserDefaults(text: deviceuuid_string, key: deviceuuid_key)
                    saveTextToUserDefaults(text: textToSave, key: "secondname")
                    self.delegate?.didDismissDotDeviceListController()
                    self.dismiss(animated: true, completion: nil)
                   
                    case .cancel:
                    
                    print("cancel")
                    case .destructive:
                    
                    print("destructive")
                    
                    
                }
            }))
        self.presentedAlert!.addAction(UIAlertAction(title: languageFile.getConfirmation_No(forLanguage: self.deviceListVeriable.languageCode!), style: .default, handler: { action in
                switch action.style{
                    case .default:
                    print("default")
                    
                    
                    case .cancel:
                    print("cancel")
                    
                    case .destructive:
                    print("destructive")
                    
                }
            }))
       self.present(presentedAlert!, animated: true, completion: nil)
        tableView.reloadData()
        tableView.cellForRow(at: indexPath)?.backgroundColor = .white
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.deviceListVeriable.deviceList.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
            return 120.0
        }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
         let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
         cell.contentView.subviews.forEach { $0.removeFromSuperview() }
         let peripheral = self.deviceListVeriable.deviceList[indexPath.row]
         let name: String = peripheral.deviceModel
         let uuid: String = peripheral.ipAddress
         cell.backgroundColor = .white
         let label = UILabel(frame: CGRect(x: 10, y: 10, width: 200, height: 80))
         label.text = "\(name)\n\(uuid)"
         label.numberOfLines = 2
         cell.contentView.addSubview(label)
         label.textColor = UIColor.black
         let margin: CGFloat = 25
         let imageView = UIImageView(frame: CGRect(x: cell.contentView.frame.width - 60,
                                                   y: margin,
                                                   width: 50,
                                                   height: cell.contentView.frame.height - 2 * margin))
         imageView.contentMode = .scaleAspectFit
         imageView.image = UIImage(named: "click")
         cell.contentView.addSubview(imageView)
         cell.backgroundColor = selectedIndexPaths.contains(indexPath) ? .white : .clear
         return cell
         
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
    }
    @objc func statusViewTapped()
    {
        deleteKeyFromUserDefaults(key : "saevdatainputmanully")
        self.deviceListVeriable.deviceList.removeAll()
        checkTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
          // print("KKKKKK")
            self?.performOperationIfNeeded()
                }
        print("AAAAAAAAA")
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let secondController = storyboard.instantiateViewController(withIdentifier: "save") as! SaveLocallyViewController
           
           
            secondController.languageCode = self.deviceListVeriable.languageCode
            
           
          self.present(secondController, animated: true, completion: nil)
            
        }
        print("KKKKKK")
    }
    func setupToolbar() {
        let toolbar = UIToolbar()
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toolbar)
       // let toolbarTapGesture = UITapGestureRecognizer(target: self, action: #selector(toolbarTapped))
        //toolbar.addGestureRecognizer(toolbarTapGesture)
        toolbar.backgroundColor = UIColor.white
        
        // Left button
        let leftImage = UIImage(named: "image1")?.withRenderingMode(.alwaysOriginal)
        let leftButton = UIBarButtonItem(image: leftImage, style: .plain, target: self, action: #selector(leftButtonTapped))
        
        // Flexible space
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        
        // Center label
        let label = UILabel()
        label.text = languageFile.dotdevicelist(forLanguage: self.deviceListVeriable.languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)
        
        // Function to create a 20x20 button
        func createButton(imageName: String, action: Selector) -> UIBarButtonItem {
            let image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
            let button = UIButton(type: .custom)
            button.setImage(image, for: .normal)
            
            button.frame = CGRect(x: 0, y: 0, width: 30, height: 60)
            button.widthAnchor.constraint(equalToConstant: 20).isActive = true
            button.heightAnchor.constraint(equalToConstant: 20).isActive = true
            button.addTarget(self, action: action, for: .touchUpInside)
            return UIBarButtonItem(customView: button)
        }
      
        
        func createButtontforinput(imageName: String, action: Selector) -> UIBarButtonItem {
            let containerView = UIView()
            //containerView.backgroundColor = UIColor.red
            containerView.frame = CGRect(x: 0, y: 0, width: 50, height: 60)
            let tapGesture = UITapGestureRecognizer(target: self, action: action)
            containerView.addGestureRecognizer(tapGesture)
            let image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
            let button = UIButton(type: .custom)
            button.setImage(image, for: .normal)
            button.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
            button.center = CGPoint(x: containerView.bounds.width / 2, y: containerView.bounds.height / 2)
            button.addTarget(self, action: action, for: .touchDown)
            containerView.addSubview(button)
            return UIBarButtonItem(customView: containerView)
        }
        func createButtontestforrefresing(imageName: String, action: Selector) -> UIBarButtonItem {
            let containerView = UIView()
           // containerView.backgroundColor = UIColor.blue
            containerView.frame = CGRect(x: 0, y: 0, width: 50, height: 60)
            let tapGesture = UITapGestureRecognizer(target: self, action: action)
            containerView.addGestureRecognizer(tapGesture)
            let image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
            let button = UIButton(type: .custom)
            button.setImage(image, for: .normal)
            button.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
            button.center = CGPoint(x: containerView.bounds.width / 2, y: containerView.bounds.height / 2)
            button.addTarget(self, action: action, for: .touchDown)
            containerView.addSubview(button)
            return UIBarButtonItem(customView: containerView)
        }

        // Right buttons
        
        let rightButton1 = createButtontforinput(imageName: "wifiedit", action: #selector(rightButton1Tapped))
        let rightButton3 = createButtontestforrefresing(imageName: "Group", action: #selector(rightButtonTapped))
        
        // Fixed space between right buttons
        let fixedSpace = UIBarButtonItem(barButtonSystemItem: .fixedSpace, target: nil, action: nil)
        fixedSpace.width = 10 // Adjust this value to set the desired space
        
        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace,rightButton1, fixedSpace, rightButton3], animated: false)
        
        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            toolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
            toolbar.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    @objc func rightButton1Tapped(){
        deleteKeyFromUserDefaults(key : "saevdatainputmanully")
        self.deviceListVeriable.deviceList.removeAll()
        checkTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
          // print("KKKKKK")
            self?.performOperationIfNeeded()
                }
      
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let secondController = storyboard.instantiateViewController(withIdentifier: "save") as! SaveLocallyViewController
           
            secondController.languageCode = self.deviceListVeriable.languageCode
            
           
          self.present(secondController, animated: true, completion: nil)
            
        }
       
        
    }
    
    func setupToolbar1() {
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toolbar)
        
       
        
        let leftImage = UIImage(named: "image1")
        let leftButton = UIBarButtonItem(image: leftImage, style: .plain, target: self, action: #selector(leftButtonTapped))
        
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        
        let languageFile = LanguageFile()
        let label = UILabel()
        label.text = languageFile.dotdevicelist(forLanguage: self.deviceListVeriable.languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)
        
        let rightImage1 = UIImage(named: "Group")
        let rightButton1 = createCustomBarButtonItem(with: rightImage1!, action: #selector(rightButtonTapped))
        
        let rightImage2 = UIImage(named: "Group 261")
        let rightButton2 = createCustomBarButtonItem(with: rightImage2!, action: #selector(anotherRightButtonTapped))
        
        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace, rightButton2, rightButton1], animated: false)
        
        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true
        toolbar.backgroundColor = UIColor.white
        
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.topAnchor.constraint(equalTo: view.topAnchor),
        ])
    }

    func createCustomBarButtonItem(with image: UIImage, action: Selector) -> UIBarButtonItem {
        let button = UIButton(type: .custom)
        button.setImage(image, for: .normal)
        button.addTarget(self, action: action, for: .touchUpInside)
        button.widthAnchor.constraint(equalToConstant: 16).isActive = true
        button.heightAnchor.constraint(equalToConstant: 16).isActive = true
        return UIBarButtonItem(customView: button)
    }

    @objc func anotherRightButtonTapped() {
        // Handle the second right button tap
    }

    
    @objc func leftButtonTapped() {
        self.checking  = 0
        self.empty_count = 0
        self.selectedIndexPaths.removeAll()
        self.deviceListVeriable.deviceList.removeAll()
        self.deleteTextFromUserDefaults(key: "saevdatainputmanully")
        delegate?.didDismissDotDeviceListController()
        dismisscreen()
    }
    @objc func rightButtonTapped() {
        self.empty_count = 0
        
        checkTimer?.invalidate()
                    checkTimer = nil
         self.deleteTextFromUserDefaults(key: "saevdatainputmanully")
         self.deviceListVeriable.deviceList.removeAll()
        if let ipAddress = networkUtility.getIPAddress() {
            
            DispatchQueue.global(qos: .background).async {
                DispatchQueue.main.async {
                    self.deviceListVeriable.deviceList.removeAll()
                    self.tableView.reloadData()
                    self.checking  = 0
                    self.showLoadingAlert(ip:"1")
                    
                }
                
                
                self.networkUtility.generateIPList(ipaddress: ipAddress) { ipList in
                    self.deviceListVeriable.checkingapilist = ipList
                    print("IP Address: \(self.deviceListVeriable.checkingapilist)")
                    
                    let ipList = self.deviceListVeriable.checkingapilist
                    let deviceListManager = DeviceListManager(ipList: ipList)
                    //                 deviceListManager.checkAllConnections(port: 9100, timeout: 0.3) { connectedIPs in
                    //                     if connectedIPs.isEmpty
                    //                     {
                    //                        print("Empty")
                    //                         self.dismissloading()
                    //                     }
                    //                     else {
                    //                         print("Connected IPs: \(connectedIPs)")
                    //                         var connectedIPs: [String] = connectedIPs
                    //                        self.connectToIPAddresses(ips: connectedIPs)
                    //                     }
                    //
                    //                 }
                    let connectedIPs = deviceListManager.checkAllConnections(port: 9100, timeout: 0.15)
                    
                    if connectedIPs.isEmpty
                    {
                        print("Empty")
                        self.dismissloading()
                    }
                    else {
                        print("Connected IPs: \(connectedIPs)")
                        var connectedIPs: [String] = connectedIPs
                        self.connectToIPAddresses(ips: connectedIPs)
                    }
                }
            }
         } else {
             print("Could not retrieve IP address")
             self.dismissloading()
         }
         SPIndicator.present(title: languageFile.getRefreshing(forLanguage: self.deviceListVeriable.languageCode!), message: languageFile.getRefreshing_message(forLanguage: self.deviceListVeriable.languageCode!), preset: .done, from: .bottom)
         
    }
    
    
//    func showLoadingAlert() {
//        DispatchQueue.main.async {
//            self.dismissLoadingAlert()
//            let alertController = UIAlertController(title: self.languageFile.getSearchingPrinters(forLanguage: self.deviceListVeriable.languageCode!), message: "\n\n", preferredStyle: .alert)
//                    let indicator = UIActivityIndicatorView(style: .medium)
//                    indicator.center = CGPoint(x: 135.0, y: 65.5)
//                    indicator.color = .gray
//                    indicator.startAnimating()
//                    alertController.view.addSubview(indicator)
//            self.present(alertController, animated: true, completion: nil)
//        }
//    }
//    func showLoadingAlert(ip: String) {
//        DispatchQueue.main.async {
//            print("get geng xin ip"+ip)
//            self.dismissLoadingAlert()
//            let alertController = UIAlertController(
//                title: self.languageFile.getSearchingPrinters(forLanguage: self.deviceListVeriable.languageCode!),
//                message: "\(ip)\n\n",
//                preferredStyle: .alert
//            )
//
//            let indicator = UIActivityIndicatorView(style: .medium)
//            indicator.center = CGPoint(x: 135.0, y: 65.5)
//            indicator.color = .gray
//            indicator.startAnimating()
//            alertController.view.addSubview(indicator)
//
//            self.present(alertController, animated: true, completion: nil)
//        }
//    }
//    func showLoadingAlert(ip: String) {
//        DispatchQueue.main.async {
//            print("get geng xin ip: \(ip)")
//            if Thread.isMainThread {
//                       print("UI 更新在主线程中")
//                   } else {
//                       print("UI 更新不在主线程中")
//                   }
//
//            // 先关闭之前的 alertController
//            self.dismissLoadingAlert()
//
//            // 创建新的 alertController
//            let alertController = UIAlertController(
//                title: self.languageFile.getSearchingPrinters(forLanguage: self.deviceListVeriable.languageCode!),
//                message: "\(ip)\n\n",
//                preferredStyle: .alert
//            )
//
//            // 设置加载指示器
//            let indicator = UIActivityIndicatorView(style: .medium)
//            indicator.center = CGPoint(x: 135.0, y: 65.5)
//            indicator.color = .gray
//            indicator.startAnimating()
//            alertController.view.addSubview(indicator)
//
//            // 显示新的 alertController
//            self.present(alertController, animated: true, completion: nil)
//
//
//        }
//    }
//    func showLoadingAlert(ip: String) {
//        DispatchQueue.main.async {
//            print("显示弹窗: \(ip)")
//
//            // 如果 alertController 已经存在，直接更新 message，而不是重新创建
//            if let alertController = self.deviceListVeriable.alertController {
//                alertController.message = "\(ip)\n\n"
//                return // 直接返回，不创建新的 alertController
//            }
//
//            // 如果 alertController 还不存在，才创建新的
//            let alertController = UIAlertController(
//                title: self.languageFile.getSearchingPrinters(forLanguage: self.deviceListVeriable.languageCode!),
//                message: "\(ip)\n\n",
//                preferredStyle: .alert
//            )
//
//            // 添加加载指示器
//            let indicator = UIActivityIndicatorView(style: .medium)
//            indicator.center = CGPoint(x: alertController.view.bounds.size.width / 2,
//                                       y: alertController.view.bounds.size.height / 2)
//            indicator.color = .gray
//            indicator.startAnimating()
//            alertController.view.addSubview(indicator)
//
//            // 存储 alertController
//            self.deviceListVeriable.alertController = alertController
//
//            // 显示弹窗
//            self.present(alertController, animated: true, completion: nil)
//        }
//    }

    func showLoadingAlert(ip: String) {
        DispatchQueue.main.async {
            
//            if let alertController = self.deviceListVeriable.alertController {
//                if alertController.isBeingDismissed || alertController.presentingViewController == nil {
//                    self.deviceListVeriable.alertController = nil
//                } else {
//                    print("llllllaaaaaa")
//                    alertController.message = "\(ip)\n\n"
//                    return // 直接返回，不创建新的 alert
//                }
//            }
//
            

            // 如果 alertController 已经存在，直接更新 message，而不是重新创建
            if let alertController = self.deviceListVeriable.alertController {
                alertController.message = "\(ip)\n\n"
                
                // 确保加载指示器仍然存在
                if let existingIndicator = alertController.view.subviews.first(where: { $0 is UIActivityIndicatorView }) as? UIActivityIndicatorView {
                    existingIndicator.startAnimating() // 确保动画在运行
                } else {
                    // 重新添加加载指示器（防止意外消失）
                    let indicator = UIActivityIndicatorView(style: .medium)
                    indicator.center = CGPoint(x: alertController.view.bounds.size.width / 2,
                                               y: alertController.view.bounds.size.height / 2)
                    indicator.color = .gray
                    indicator.startAnimating()
                    alertController.view.addSubview(indicator)
                }
                print("显示弹窗aaa: \(ip)")
                return // 直接返回，不创建新的 alertController
            }

            // 如果 alertController 还不存在，才创建新的
            let alertController = UIAlertController(
                title: self.languageFile.getSearchingPrinters(forLanguage: self.deviceListVeriable.languageCode!),
                message: "\(ip)\n\n",
                preferredStyle: .alert
            )

            // 设置加载指示器
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.center = CGPoint(x: 135.0, y: 65.5)
            indicator.color = .gray
            indicator.startAnimating()
            alertController.view.addSubview(indicator)
            
            
//            // 添加加载指示器
//            let indicator = UIActivityIndicatorView(style: .medium)
//            indicator.translatesAutoresizingMaskIntoConstraints = false
//            indicator.color = .gray
//            indicator.startAnimating()
//            alertController.view.addSubview(indicator)

//            // 约束让指示器居中
//            NSLayoutConstraint.activate([
//                indicator.centerXAnchor.constraint(equalTo: alertController.view.centerXAnchor),
//                indicator.bottomAnchor.constraint(equalTo: alertController.view.bottomAnchor, constant: -50)
//            ])

            // 存储 alertController
            self.deviceListVeriable.alertController = alertController

            // 显示弹窗
            self.present(alertController, animated: true, completion: nil)
        }
    }
    func showLoadingAlert1(ip: String) {
        DispatchQueue.main.async {
            // 如果 alertController 仍然存在，但已被 dismiss，则创建新的
            if let alertController = self.deviceListVeriable.alertController {
                if alertController.isBeingDismissed || alertController.presentingViewController == nil {
                    self.deviceListVeriable.alertController = nil
                } else {
                    print("llllllaaaaaa")
                    alertController.message = "\(ip)\n\n"
                    return // 直接返回，不创建新的 alert
                }
            }

            // 重新创建 AlertController
            let alertController = UIAlertController(
                title: self.languageFile.getSearchingPrinters(forLanguage: self.deviceListVeriable.languageCode!),
                message: "\(ip)\n\n",
                preferredStyle: .alert
            )

            // 添加加载指示器
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.center = CGPoint(x: alertController.view.bounds.size.width / 2,
                                       y: alertController.view.bounds.size.height / 2)
            indicator.color = .gray
            indicator.startAnimating()
            alertController.view.addSubview(indicator)

            // 存储 alertController
            self.deviceListVeriable.alertController = alertController

            // 显示 alert
            self.present(alertController, animated: true, completion: nil)
        }
    }



    func dismissLoadingAlert() {
        DispatchQueue.main.async {
            if let presentedViewController = self.presentedViewController as? UIAlertController {
                if presentedViewController == self.presentedAlert {
                    // This is the alert we are about to present, so we do nothing
                    return
                }
                else{
                    // Otherwise, dismiss the alert
                    presentedViewController.dismiss(animated: true, completion: nil)
                }
                
            }
        }
    }

//    func dismissLoadingAlert() {
//        DispatchQueue.main.async {
//            if let alertController = self.deviceListVeriable.alertController, alertController.isBeingPresented {
//                alertController.dismiss(animated: true, completion: nil)
//            }
//        }
//    }
    
    func dismissloading() {
        DispatchQueue.main.async {
            if let presentedViewController = self.presentedViewController as? UIAlertController {
                presentedViewController.dismiss(animated: true) { [weak self] in
                    guard let self = self else { return }
                    self.deviceListVeriable.alertController = nil // 清除旧的 alert
                }
            }
        }
    }

    
//    func dismissloading(){
//
//        DispatchQueue.main.async {
//
//              if let presentedViewController = self.presentedViewController as? UIAlertController {
//                  if presentedViewController == self.presentedAlert {
//                      // This is the alert we are about to present, so we do nothing
//                      return
//                  }
//                  else{
//                      // Otherwise, dismiss the alert
//                      presentedViewController.dismiss(animated: true, completion: nil)
//                  }
//
//              }
//          }
//    }
    //
    func dismissloading22(){
        DispatchQueue.main.async {
            if let presentedViewController = self.presentedViewController {
                if presentedViewController.isKind(of: UIAlertController.self) {
                  
                    presentedViewController.dismiss(animated: true, completion: nil)
                }
            }
        }
    }
    //
    
    
}
