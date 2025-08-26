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
        
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let peripheral_selected = self.deviceListVeriable.deviceList[indexPath.row]
         let devicename = peripheral_selected.deviceModel
            let devicenamfe = peripheral_selected.deviceModel
        let alert = UIAlertController(title: languageFile.getConfirmation(forLanguage: self.deviceListVeriable.languageCode!), message: "\(languageFile.getConfirmation_message(forLanguage: self.deviceListVeriable.languageCode!)) \n \(devicenamfe).", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: languageFile.getConfirmation_ok(forLanguage: self.deviceListVeriable.languageCode!), style: .default, handler: { action in
                switch action.style{
                    case .default:
                    let devicenamfe = peripheral_selected.deviceModel ?? "Unknown"
                    let textToSave = devicenamfe
                    let key = "myTextKeydot"
                    saveTextToUserDefaults(text: textToSave, key: key)
                   
                    let deviceuuid = peripheral_selected.ipAddress ?? "Unknown"
                    let deviceuuid_string = deviceuuid
                    let deviceuuid_key = "deviceuuiddot"

                    // Save the text
                    saveTextToUserDefaults(text: deviceuuid_string, key: deviceuuid_key)
                   
                    self.dismiss(animated: true, completion: nil)
                   
                    case .cancel:
                    
                    print("cancel")
                    case .destructive:
                    
                    print("destructive")
                    
                    
                }
            }))
        alert.addAction(UIAlertAction(title: languageFile.getConfirmation_No(forLanguage: self.deviceListVeriable.languageCode!), style: .default, handler: { action in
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
    func setupToolbar() {
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toolbar)
        let toolbarTapGesture = UITapGestureRecognizer(target: self, action: #selector(toolbarTapped))
        toolbar.addGestureRecognizer(toolbarTapGesture)
        let leftImage = UIImage(named: "image1")
        let leftButton = UIBarButtonItem(image: leftImage, style: .plain, target: self, action: #selector(leftButtonTapped))
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let languageFile = LanguageFile()
        let label = UILabel()
        label.text = languageFile.dotdevicelist(forLanguage:  self.deviceListVeriable.languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)
        let rightImage = UIImage(named: "Group")
        let rightButton = UIBarButtonItem(image: rightImage, style: .plain, target: self, action: #selector(rightButtonTapped))
        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace, rightButton], animated: false)
        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true
        toolbar.backgroundColor = UIColor.white
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.topAnchor.constraint(equalTo: view.topAnchor),
        ])
    }
    @objc func toolbarTapped() {
       
       dismisscreen()
        }
    @objc func leftButtonTapped() {
       
        dismisscreen()
    }
    @objc func rightButtonTapped() {
        if let ipAddress = networkUtility.getIPAddress() {
            DispatchQueue.main.async {
                self.deviceListVeriable.deviceList.removeAll()
                self.tableView.reloadData()
              
            }
            self.showLoadingAlert()
           
            networkUtility.generateIPList(ipaddress: ipAddress) { ipList in
                self.deviceListVeriable.checkingapilist = ipList
                print("IP Address: \(self.deviceListVeriable.checkingapilist)")
                
                let ipList = self.deviceListVeriable.checkingapilist
                let deviceListManager = DeviceListManager(ipList: ipList)
                deviceListManager.checkAllConnections(port: 9100, timeout: 0.1) { connectedIPs in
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
    
    
    func showLoadingAlert() {
        DispatchQueue.main.async {
            self.dismissLoadingAlert()
            let alertController = UIAlertController(title: self.languageFile.getSearchingPrinters(forLanguage: self.deviceListVeriable.languageCode!), message: "\n\n", preferredStyle: .alert)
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
            if let alertController = self.deviceListVeriable.alertController, alertController.isBeingPresented {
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
    
}
