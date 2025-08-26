
import UIKit
import SPIndicator
import CoreBluetooth
import NetworkExtension
import CoreLocation


class SettingsBluetoothListController: UIViewController, UITableViewDataSource, UITableViewDelegate , CBCentralManagerDelegate,
                                       CBPeripheralDelegate ,UIScrollViewDelegate, BLEManagerDelegate {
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
//                                if let modelNo = model["modelNo"] as? String {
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
        // 约定一个在 UserDefaults 存储的键名
        let userDefaultsKey = "DotModelNoListKeyFromSet"
        
        // 请求地址
        //let urlString = "https://jiapuv.com:8033/tht/allWifiModelInfo"
        let urlString = "https://grozziieget.zjweiting.com:8033/tht/allWifiModelInfo"
        // 如果 URL 转换失败，回退到本地或返回空数组
        guard let url = URL(string: urlString) else {
            print("Invalid URL.")
            
            // 读取本地
            let storedList = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] ?? []
            completion(storedList)
            
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            // 1. 如果请求出错，回退本地
            if let error = error {
                print("Error: \(error.localizedDescription)")
                let storedList = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] ?? []
                completion(storedList)
                return
            }
            
            // 2. 如果 data 为空，回退本地
            guard let data = data else {
                print("No data received")
                let storedList = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] ?? []
                completion(storedList)
                return
            }
            
            do {
                // 3. 解析 JSON
                let json = try JSONSerialization.jsonObject(with: data, options: [])
                var modelNoList: [String] = []
                
                if let models = json as? [[String: Any]] {
                    for model in models {
                        if let type = model["type"] as? String,
                           type.lowercased() == "dot plus" {
                            // 将 "modelNo" 加入列表
                            if let modelNo = model["modelNo"] as? String {
                                modelNoList.append(modelNo)
                            }
                        }
                    }
                }
                
                // 4. 判断返回的 modelNoList 是否为空
                if !modelNoList.isEmpty {
                    // 从本地读取一次，判断是否覆盖
                    let storedList = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] ?? []
                    
                    // 示例逻辑：只有在本地是空的情况下才进行存储
                    if storedList.isEmpty {
                        UserDefaults.standard.set(modelNoList, forKey: userDefaultsKey)
                        print("本地为空，已写入新数据。")
                    } else {
                        print("本地已有非空数据，不再覆盖。")
                    }
                    
                    // 最终把从网络拿到的数据回调
                    completion(modelNoList)
                } else {
                    // 如果从服务器拿到空数组，回退本地
                    print("Fetched empty array, fallback to local.")
                    let storedList = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] ?? []
                    completion(storedList)
                }
                
            } catch {
                // 5. 解析失败，回退本地
                print("Error parsing JSON: \(error.localizedDescription)")
                let storedList = UserDefaults.standard.array(forKey: userDefaultsKey) as? [String] ?? []
                completion(storedList)
            }
        }
        
        task.resume()
    }

    func bleManager(_ bleManager: BLEManager, didDiscoverPeripheral peripheral: CBPeripheral) {
       
        
        if var   name = peripheral.name, !name.isEmpty {
            print(name)
          if   name.contains("BLE") {
              name = name.replacingOccurrences(of: "(BLE)", with: "")
              let newName = ""+name
              if let lastIndex = newName.lastIndex(of: "-") {
                  let modifiedName = String(newName.prefix(upTo: lastIndex))
                  if !discoveredPeripheralIdentifiers.contains(peripheral.identifier) {
                      if self.modelNoList.contains(modifiedName)
                      {
                          discoveredPeripheralIdentifiers.insert(peripheral.identifier)
                          discoveredPeripherals.append(peripheral)
                      }
                     
                          
                         
                      
                      
                  }
                     
              } else {
                  
              }
              
            } else {
                
            }
        }
    }
    
    func bleManager(_ bleManager: BLEManager, didConnectToPeripheral peripheral: CBPeripheral) {
        print("KKKK")
    }
    
    func bleManager(_ bleManager: BLEManager, didReceiveData data: Data) {
        print("KKKK")
    }
    
    func bleManager(_ bleManager: BLEManager, didWriteData data: Data, error: (any Error)?) {
        print("KKKK")
    }
    
    func bleManager(_ bleManager: BLEManager, didDiscoverCharacteristics readCharacteristic: CBCharacteristic?, writeCharacteristic: CBCharacteristic?) {
        print("KKKK")
    }
    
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
    var bleManager: BLEManager?
    var modelNoList: [String] = []
    var alertController: UIAlertController!
   private  var activityIndicator: UIActivityIndicatorView!
    struct DeviceInfo {
        let bleName: String
        let bleUUID: String
    }
    var deviceList: [DeviceInfo] = []
    func showLoadingAlert() {
        DispatchQueue.main.async {
            self.dismissLoadingAlert()
            let alertController = UIAlertController(title: self.languageFile.searchinggggg(forLanguage: self.languageCode!), message: "\n\n", preferredStyle: .alert)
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
            if let alertController = self.alertController, alertController.isBeingPresented {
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
    var selectedIndexPaths = Set<IndexPath>()
    //Name-6FABC7(BLE)
    override func viewDidLoad() {
        super.viewDidLoad()
        setupScrollView()
        setupToolbar()
       setuptableview()
        self.selectedIndexPaths.removeAll()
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
                            tableView.topAnchor.constraint(equalTo: view.topAnchor, constant: 60 + 50),
                            tableView.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -120),
                        ])
        self.deviceList.removeAll()
        self.showLoadingAlert()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.fetchModelNo { modelNoList in
                DispatchQueue.main.async {
                    print("kkkkkkk \(modelNoList)")
                    self.modelNoList =  modelNoList
                    
                    self.discoveredPeripherals.removeAll()
                    self.centralManager = CBCentralManager(delegate: self, queue: nil)
                    if self.isMyPeripheralConected == true {
                        self.disconnectFromPeripheral()
                    }
                   // self.bleManager = BLEManager()
                    //self.bleManager?.delegate = self
                  
                    DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
                        print("KKIKIKIKIKI")
                            self.dismissloading()
                            self.tableView.reloadData()
                       // self.bleManager?.stopscan()
                        
                        print(self.discoveredPeripherals)
                         }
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
    }
    
            func centralManagerDidUpdateState(_ central: CBCentralManager) {
                if central.state == .poweredOn {
                    centralManager.scanForPeripherals(withServices: nil, options: nil)
                } else {
                }
            }
            
            func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi: NSNumber) {
                guard !discoveredPeripheralIdentifiers.contains(peripheral.identifier) else {
                    return
                }
                let name_get: String = peripheral.name ?? "Unknown Device"
               // print(name_get)
                /*
                 if var   name = peripheral.name, !name.isEmpty {
                   if   name.contains("BLE") {
                       name = name.replacingOccurrences(of: "(BLE)", with: "")
                       let newName = ""+name
                       if let lastIndex = newName.lastIndex(of: "-") {
                           let modifiedName = String(newName.prefix(upTo: lastIndex))
                               discoveredPeripheralIdentifiers.insert(peripheral.identifier)
                               discoveredPeripherals.append(peripheral)
                               DispatchQueue.main.async {
                                   self.tableView.reloadData()
                               }
                       } else {
                           
                       }
                       
                     } else {
                         
                     }
                 }
                 */
            var bleName = ""
                var bleUUID = ""
                
                if var   name = peripheral.name, !name.isEmpty {
                    bleName = peripheral.name!
                    
                  if   name.contains("BLE") {
                      name = name.replacingOccurrences(of: "(BLE)", with: "")
                      let newName = ""+name
                      if let lastIndex = newName.lastIndex(of: "-") {
                          let modifiedName = String(newName.prefix(upTo: lastIndex))
                          print("modelNoList :  \(modelNoList)   modifiedName : \(modifiedName)")
                          
                              if self.modelNoList.contains(modifiedName)
                              {
                                  print("SSSSSS \(peripheral)")
                                  let device = DeviceInfo(
                                      bleName: bleName,
                                      bleUUID: peripheral.identifier.uuidString
                                  )
                                  deviceList.append(device)
                                  discoveredPeripheralIdentifiers.insert(peripheral.identifier)
                                  discoveredPeripherals.append(peripheral)
                              }
                             
                                  
                                 
                              
        
                          }
                             
                     
                      
                    } else {
                        
                    }
                }
            }
    func disconnectFromPeripheral() {
        if let peripheral = peripheral {
            centralManager?.cancelPeripheralConnection(peripheral)
        }
    }
    
            func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
                return discoveredPeripherals.count
            }
            
            func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
                let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
                                cell.contentView.subviews.forEach { $0.removeFromSuperview() }
                                let peripheral = deviceList[indexPath.row]
                                let name: String = peripheral.bleName ?? "Unknown Device"
                
                                let uuid: String = peripheral.bleUUID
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
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
            return 120.0
        }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let peripheral_selected = deviceList[indexPath.row]
        tableView.cellForRow(at: indexPath)?.backgroundColor = .white
        selectedIndexPaths.insert(indexPath)
         let devicename = peripheral_selected.bleUUID
        let languageFile = LanguageFile()
      
            let devicenamfe = peripheral_selected.bleName
            let alert = UIAlertController(title: languageFile.getConfirmation(forLanguage: languageCode!), message: "\(languageFile.getConfirmation_message(forLanguage: languageCode!)) \n \(devicenamfe).", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: languageFile.getConfirmation_ok(forLanguage: languageCode!), style: .default, handler: { action in
                switch action.style{
                    case .default:
                    let devicenamfe = peripheral_selected.bleName ?? "Unknown"
                    let textToSave = devicenamfe
                    let key = "myTextKeysettings"
                    saveTextToUserDefaults(text: textToSave, key: key)
                    if let retrievedText = retrieveTextFromUserDefaults(key: key) {
                      
                    } else {
                       
                    }
                    let deviceuuid = peripheral_selected.bleUUID
                    let deviceuuid_string = deviceuuid
                    let deviceuuid_key = "deviceuuidsettings"
                    saveTextToUserDefaults(text: deviceuuid_string, key: deviceuuid_key)
                    if let retrievedText11 = retrieveTextFromUserDefaults(key: deviceuuid_key) {
                    } else {
                        print("Text not found in UserDefaults.")
                    }
                    self.discoveredPeripherals.removeAll()
                    self.discoveredPeripheralIdentifiers.removeAll()
                    self.disconnectFromPeripheral()
                    print(textToSave)
                    
                    self.dismiss(animated: true, completion: nil)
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
            
        tableView.reloadData()
        tableView.cellForRow(at: indexPath)?.backgroundColor = .white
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
        label.text = languageFile.getBluetoothDeviceText(forLanguage: languageCode!)
        label.textColor = UIColor.black
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        let labelButton = UIBarButtonItem(customView: label)
        let rightImage = UIImage(named: "Group")
        let rightButton = UIBarButtonItem(image: rightImage, style: .plain, target: self, action: #selector(rightButtonTapped))
        toolbar.setItems([leftButton, flexibleSpace, labelButton, flexibleSpace, rightButton], animated: false)
        toolbar.heightAnchor.constraint(equalToConstant: 60).isActive = true
        NSLayoutConstraint.activate([
            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.topAnchor.constraint(equalTo: view.topAnchor),
        ])
    }
    @objc func toolbarTapped() {
        print(allapidata)
            // Handle toolbar tap
        self.deviceList.removeAll()
        self.modelNoList.removeAll()
        self.discoveredPeripherals.removeAll()
        self.discoveredPeripheralIdentifiers.removeAll()
        self.disconnectFromPeripheral()
        self.dismiss(animated: true, completion: nil)
        }
    @objc func leftButtonTapped() {
        print(allapidata)
        // Handle left button tap
        self.deviceList.removeAll()
        self.modelNoList.removeAll()
        self.discoveredPeripherals.removeAll()
        self.discoveredPeripheralIdentifiers.removeAll()
        self.disconnectFromPeripheral()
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
        self.deviceList.removeAll()
        tableView.reloadData()
        self.showLoadingAlert()
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
            print("KKIKIKIKIKI")
                self.dismissloading()
                self.tableView.reloadData()
            self.bleManager?.stopscan()
           
             }
        
        SPIndicator.present(title: languageFile.getRefreshing(forLanguage: languageCode!), message: languageFile.getRefreshing_message(forLanguage: languageCode!), preset: .done, from: .bottom)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            
        }
        
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
           
        }
        
        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
          
        }
        
        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            self.discoveredPeripherals.removeAll()
            self.discoveredPeripheralIdentifiers.removeAll()
            self.disconnectFromPeripheral()
            
        }
    
  }
              
   
        

