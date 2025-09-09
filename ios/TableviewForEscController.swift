//
//  TableviewForEscController.swift
//  Runner
//
//  Created by sang on 20/11/23.
//

//
//  TableviewForEscController.swift
//  PickerViewSelected
//
//  Created by sang on 19/11/23.
//

import UIKit
import SPIndicator
import CoreBluetooth


class TableviewForEscController: UIViewController, UITableViewDataSource, UITableViewDelegate , CBCentralManagerDelegate, CBPeripheralDelegate ,UIScrollViewDelegate {
    let scrollView: UIScrollView = {
            let scrollView = UIScrollView()
            scrollView.translatesAutoresizingMaskIntoConstraints = false
            return scrollView
        }()
    var isMyPeripheralConected = false
    var centralManager: CBCentralManager!
        var discoveredPeripherals: [CBPeripheral] = []
    let tableView = UITableView()
    let toolbar = UIToolbar()
    var discoveredPeripheralIdentifiers: Set<UUID> = []
    var peripheral:CBPeripheral!
    var languageCode:String?
    var allapidata: [String] = []
    var maintext: [String] = []
    var modifyingtext: [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupScrollView()
        setupToolbar()
       setuptableview()
        //setup bluetooth
       
        discoveredPeripherals
            .removeAll()
        centralManager = CBCentralManager(delegate: self, queue: nil)
        centralManager = CBCentralManager(delegate: self, queue: nil)
        if isMyPeripheralConected == true {
            disconnectFromPeripheral()
        }
                
                // Set up the table view
        tableView.dataSource = self
                  tableView.delegate = self
                  tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
                  scrollView.addSubview(tableView)
                  tableView.translatesAutoresizingMaskIntoConstraints = false
                  tableView.backgroundColor = .white
                  
        NSLayoutConstraint.activate([
                            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
                            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
                            tableView.heightAnchor.constraint(equalTo: view.heightAnchor),
                            tableView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                            tableView.topAnchor.constraint(equalTo: view.topAnchor, constant: 60 + 50), // 60 is the toolbar height, 50 is the distance from the toolbar
                            tableView.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -120),
                        ])
            }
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
    }
            
            // MARK: - CBCentralManagerDelegate
            
            func centralManagerDidUpdateState(_ central: CBCentralManager) {
                if central.state == .poweredOn {
                    // Start scanning for Bluetooth devices
                    centralManager.scanForPeripherals(withServices: nil, options: nil)
                } else {
                    // Handle other states (e.g., .poweredOff, .unsupported, .unauthorized, .resetting, .unknown)
                }
            }
            
            func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi: NSNumber) {
                // Add the discovered peripheral to the array
                guard !discoveredPeripheralIdentifiers.contains(peripheral.identifier) else {
                   // print("Peripheral already in the list: \(peripheral)")
                    return
                }

                // Add the discovered peripheral to the set and array
                let name_get: String = peripheral.name ?? "Unknown Device"
                if var   name = peripheral.name, !name.isEmpty {
                    print("CONeeee")
                  if   name.contains("BLE") {
                        print("The name contains 'BLE'")
                      name = name.replacingOccurrences(of: "(BLE)", with: "")
                          print("Modified name: \(name)")
                      let newName = ""+name

                      // Modify the new name
                      if let lastIndex = newName.lastIndex(of: "-") {
                          let modifiedName = String(newName.prefix(upTo: lastIndex))
                          print("Modified Name: \(modifiedName)")
                          if(allapidata.contains(modifiedName))
                          {
                              print("Contains")
                              discoveredPeripheralIdentifiers.insert(peripheral.identifier)
                              discoveredPeripherals.append(peripheral)
                              DispatchQueue.main.async {
                                  self.tableView.reloadData()
                              }
                          }
                          else{
                              print("Not get")
                          }
                      } else {
                          print("Name does not contain '-'")
                      }
                      
                      
                      
                      
                      
                    } else {
                        print("The name does not contain 'BLE'")
                    }
                }
                
              

                //print("Peripheral added to the list: \(peripheral)")

                // Reload the table view on the main thread
             
            }
    func disconnectFromPeripheral() {
        if let peripheral = peripheral {
            centralManager?.cancelPeripheralConnection(peripheral)
        }
    }
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        isMyPeripheralConected = false //when connected change to true
        var statusMessage = "Disconnected from device: " + BEAN_NAME.description
        //print("Disconnected \(peripheral.name ?? "Unknown Peripheral")")
        let  hh =  "Disconnected \(peripheral.name ?? "Unknown Peripheral")"
        SPIndicator.present(title: "\(languageFile.getConnetced(forLanguage: languageCode!))", message: "\(languageFile.getConnetced(forLanguage: languageCode!))  \(peripheral.name)", preset: .done, from: .bottom)
        
    }
            
            // MARK: - UITableViewDataSource methods
            
            func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
                return discoveredPeripherals.count
            }
            
            func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
                                cell.contentView.subviews.forEach { $0.removeFromSuperview() } // Remove previous subviews
                                
                                let peripheral = discoveredPeripherals[indexPath.row]
                                let name: String = peripheral.name ?? "Unknown Device"
                                let uuid: String = peripheral.identifier.uuidString
                                cell.backgroundColor = .white
                                
                                // Add a label to the left side
                                let label = UILabel(frame: CGRect(x: 10, y: 10, width: 200, height: 80)) // Adjust width and height as needed
                                label.text = "\(name)\n\(uuid)"
                                label.numberOfLines = 2 // Set the number of lines to 2
                                cell.contentView.addSubview(label)
                                label.textColor = UIColor.black
                                
                                // Add an image view to the right side vertically
                                let margin: CGFloat = 25
                                let imageView = UIImageView(frame: CGRect(x: cell.contentView.frame.width - 60,
                                                                          y: margin,
                                                                          width: 50,
                                                                          height: cell.contentView.frame.height - 2 * margin))
                                imageView.contentMode = .scaleAspectFit // Adjust content mode as needed
                                imageView.image = UIImage(named: "click") // Replace with your image name
                                cell.contentView.addSubview(imageView)
                                
                                return cell
            }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
            return 120.0
        }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let peripheral_selected = discoveredPeripherals[indexPath.row]
        self.peripheral = peripheral_selected
        self.peripheral.delegate = self
        //print("Selected \(peripheral_selected)")
        if let previouslyConnectedPeripheral = self.peripheral {
            if previouslyConnectedPeripheral.state == .connected {
                self.centralManager.cancelPeripheralConnection(previouslyConnectedPeripheral)
               // print("Disconnecting from the previously connected peripheral")
            }
        }
    
         let devicename = peripheral_selected.identifier.uuidString
        print(peripheral_selected.state)
        let languageFile = LanguageFile()
        if peripheral_selected.state == .disconnected{
            //print("Conneeceee")
          
            let devicenamfe = peripheral_selected.name
            let alert = UIAlertController(title: languageFile.getConfirmation(forLanguage: languageCode!), message: "\(languageFile.getConfirmation_message(forLanguage: languageCode!)) \n \(devicenamfe).", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: languageFile.getConfirmation_ok(forLanguage: languageCode!), style: .default, handler: { action in
                switch action.style{
                    case .default:
                    
                    self.peripheral = peripheral_selected
                    self.peripheral.delegate = self
                    
                    self.centralManager.connect(self.peripheral, options: nil)
                    
                   // print("default")
                   //save
                    // Example usage
                    let devicenamfe = peripheral_selected.name ?? "Unknown"
                    let textToSave = devicenamfe
                    let key = "myTextKey"

                    // Save the text
                    saveTextToUserDefaults(text: textToSave, key: key)

                    // Retrieve the text
                    if let retrievedText = retrieveTextFromUserDefaults(key: key) {
                        //print("Retrieved Text: \(retrievedText)")
                    } else {
                        //print("Text not found in UserDefaults.")
                    }
                    //save identifier
                    
                    let deviceuuid = peripheral_selected.identifier.uuidString.description ?? "Unknown"
                    let deviceuuid_string = deviceuuid
                    let deviceuuid_key = "deviceuuid"

                    // Save the text
                    saveTextToUserDefaults(text: deviceuuid_string, key: deviceuuid_key)

                    // Retrieve the text
                    if let retrievedText11 = retrieveTextFromUserDefaults(key: deviceuuid_key) {
                       // print("Retrieved Text: \(retrievedText11)")
                    } else {
                        print("Text not found in UserDefaults.")
                    }
                    //save identifier
                   
                    
                   
                    case .cancel:
                    
                    print("cancel")
                    
                    
                    case .destructive:
                    
                    print("destructive")
                    
                    
                }
            }))
            alert.addAction(UIAlertAction(title: languageFile.getConfirmation_No(forLanguage: languageCode!), style: .default, handler: { action in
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
        else{
            
            let devicenamfe = peripheral_selected.name
            let alert =  UIAlertController(title: languageFile.getConfirmation(forLanguage: languageCode!), message: "\(languageFile.getConfirmation_message(forLanguage: languageCode!)) \n \(devicenamfe).", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: languageFile.getConfirmation_ok(forLanguage: languageCode!), style: .default, handler: { action in
                switch action.style{
                    case .default:
                    self.peripheral = peripheral_selected
                    self.peripheral.delegate = self
                    
                    self.centralManager.connect(self.peripheral, options: nil)
                    

                   // print("default")
                    
                    // Example usage
                    let devicenamfe = peripheral_selected.name ?? "Unknown"
                    let textToSave = devicenamfe
                    let key = "myTextKey"

                    // Save the text
                    saveTextToUserDefaults(text: textToSave, key: key)

                    // Retrieve the text
                    if let retrievedText = retrieveTextFromUserDefaults(key: key) {
                       // print("Retrieved Text: \(retrievedText)")
                    } else {
                        //print("Text not found in UserDefaults.")
                    }
                    
                    let deviceuuid = peripheral_selected.identifier.uuidString.description ?? "Unknown"
                    let deviceuuid_string = deviceuuid
                    let deviceuuid_key = "deviceuuid"

                    // Save the text
                    saveTextToUserDefaults(text: deviceuuid_string, key: deviceuuid_key)

                    // Retrieve the text
                    if let retrievedText11 = retrieveTextFromUserDefaults(key: deviceuuid_key) {
                        //print("Retrieved Text: \(retrievedText11)")
                    } else {
                        //print("Text not found in UserDefaults.")
                    }
                   
                    
                    case .cancel:
                    
                    print("cancel")
                    
                    
                    case .destructive:
                    
                    print("destructive")
                    
                    
                }
            }))
            alert.addAction(UIAlertAction(title: languageFile.getConfirmation_No(forLanguage: languageCode!), style: .default, handler: { action in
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
            //print("Device is not connected")
        }
    }
    func setuptableview(){
        tableView.dataSource = self
                  tableView.delegate = self
                  tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
                  scrollView.addSubview(tableView)
                  tableView.translatesAutoresizingMaskIntoConstraints = false
                  tableView.backgroundColor = .white
                  
        NSLayoutConstraint.activate([
                            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
                            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
                            tableView.heightAnchor.constraint(equalTo: view.heightAnchor),
                            tableView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                            tableView.topAnchor.constraint(equalTo: view.topAnchor, constant: 60 + 50), // 60 is the toolbar height, 50 is the distance from the toolbar
                            tableView.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -120),
                        ])
    }

     // MARK: - UITableViewDataSource methods

    
    func setupToolbar() {
      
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
        let languageFile = LanguageFile()
        let label = UILabel()
        label.text = languageFile.getBluetoothDeviceText(forLanguage: languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)

        // Add right image
        let rightImage = UIImage(named: "Group")
        let rightButton = UIBarButtonItem(image: rightImage, style: .plain, target: self, action: #selector(rightButtonTapped))

        // Set up the toolbar with the left button, label, and right button
        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace, rightButton], animated: false)

        // Set toolbar height constraint
        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true

        // Set toolbar layout constraints
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.topAnchor.constraint(equalTo: view.topAnchor),
        ])
    }
    @objc func toolbarTapped() {
        print(allapidata)
            // Handle toolbar tap
        discoveredPeripherals.removeAll()
        discoveredPeripheralIdentifiers.removeAll()
        disconnectFromPeripheral()
        self.dismiss(animated: true, completion: nil)
        }
    @objc func leftButtonTapped() {
        print(allapidata)
        // Handle left button tap
        discoveredPeripherals.removeAll()
        discoveredPeripheralIdentifiers.removeAll()
        disconnectFromPeripheral()
        self.dismiss(animated: true, completion: nil)
    }
    let languageFile = LanguageFile()
    @objc func rightButtonTapped() {
        // Handle right button tap
        centralManager = CBCentralManager(delegate: self, queue: DispatchQueue.main)
        centralManager = CBCentralManager(delegate: self, queue: nil)
        self.centralManager = CBCentralManager.init(delegate: self, queue: nil, options: nil)
        self.centralManager?.scanForPeripherals(withServices: nil, options: nil)
        // Clear the existing list of discovered peripherals
        discoveredPeripherals.removeAll()
        discoveredPeripheralIdentifiers.removeAll()
        tableView.reloadData()
        
        SPIndicator.present(title: languageFile.getRefreshing(forLanguage: languageCode!), message: languageFile.getRefreshing_message(forLanguage: languageCode!), preset: .done, from: .bottom)
    }
    //for bluetooth
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        let languageFile = LanguageFile()
        if let error = error {
           // print("Failed to connect to peripheral: \(error.localizedDescription)")
            SPIndicator.present(title: "\(languageFile.getFailed(forLanguage: languageCode!))", message: "\(error.localizedDescription)", preset: .error, from: .bottom)
        } else {
            //print("Failed to connect to peripheral")
            SPIndicator.present(title: "\(languageFile.getFailed(forLanguage: languageCode!))", message: "\(languageFile.getFailed_message(forLanguage: languageCode!))", preset: .error, from: .bottom)
        }
        // Perform any necessary error handling or recovery steps
        
    }
   
    
    let BEAN_NAME = "AC695X_1X(BLE)"
   @objc  func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
       
       
             isMyPeripheralConected = true
             peripheral.delegate = self
            peripheral.discoverServices(nil)
       let languageFile = LanguageFile()
     
     //  print("Connected  \(peripheral.name)")
         var statusMessage = "Connected Successfully with this device : "+BEAN_NAME.description
       
      SPIndicator.present(title: "\(languageFile.getConnetced(forLanguage: languageCode!))", message: "\(languageFile.getConnetced(forLanguage: languageCode!))  \(peripheral.name)", preset: .done, from: .bottom)
       discoveredPeripherals.removeAll()
       discoveredPeripheralIdentifiers.removeAll()
       disconnectFromPeripheral()
       
       
       self.dismiss(animated: true, completion: nil)
         
   }
  

    func centralManager(_ central: CBCentralManager, connectionEventDidOccur event: CBConnectionEvent, for peripheral: CBPeripheral) {
        print("not connect")
    }
     
     func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
                  guard let services = peripheral.services else { return }
                  
                  for service in services {
                    peripheral.discoverCharacteristics(nil, for: service)
                      //print("Discoveri")
                  }
              }
     private var printerCharacteristic: CBCharacteristic!
     func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
                 guard let characteristics = service.characteristics else { return }
                 
                 for characteristic in characteristics {
                     if characteristic.properties.contains(.writeWithoutResponse) {
                         printerCharacteristic = characteristic
                         
                        
                            self.dismiss(animated: true, completion: nil)
                         //image set
                         break
                         
                       
                     }
                 }
     }
        
}


