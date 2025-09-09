////
////  DotDeviceListController.swift
////  Runner
////
////  Created by sang on 29/6/24.
////
//
//import UIKit
//protocol  CheckingStatusofActiviotydelegate : AnyObject{
//    func didDismissDotDeviceListController()
//}
//class DotDeviceListController: UIViewController,UIScrollViewDelegate,UITableViewDataSource,
//                                UITableViewDelegate,FetchAllModelInfoCallback{
//   
//    
//    weak var delegate: CheckingStatusofActiviotydelegate?
//    
//    func onModelInfoListFetched(modelNoList: [String], dotPrinterList: [String], defaultHeightList: [String]) {
//        self.deviceListVeriable.modelNoList = modelNoList
//    }
//    
//    let connectionDeviceLabel = UILabel()
//    let passwordTextField = UITextField()
//    var printButton = UIButton(type: .system)
//    let contractView = UIView()
//    let usernameTextField = UITextField()
//    let networkUtility = NetworkUtility()
//    let deviceListVeriable = DeviceListVeriable()
//    let languageFile = LanguageFile()
//    let scrollView: UIScrollView = {
//            let scrollView = UIScrollView()
//            scrollView.translatesAutoresizingMaskIntoConstraints = false
//            return scrollView
//        }()
//    
//     let toolbar = UIToolbar()
//    let tableView = UITableView()
//    var presentedAlert: UIAlertController?
//    func deleteTextFromUserDefaults(key: String) {
//        let defaults = UserDefaults.standard
//        defaults.removeObject(forKey: key)
//        // Synchronize to persist the data immediately (optional, as it's automatically done periodically)
//        defaults.synchronize()
//    }
//    let saevdatainputmanully = "saevdatainputmanully"
//    //deleteTextFromUserDefaults(key: "sampleKey")
//    var checkTimer: Timer?
//    var isfalied = 0
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        self.selectedIndexPaths.removeAll()
//       uipartsetup()
//       
//        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
//        
//            searchingip()
//             
//             
//          
//            checkTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
//             //  print("KKKKKK")
//                self?.performOperationIfNeeded()
//                    }
//              
//              
//         
//            
//           
//         
//           
//        
//        
//    }
//    func searchingip(){
//        if let ipAddress = networkUtility.getIPAddress() {
//        checkTimer?.invalidate()
//                    checkTimer = nil
//            self.showLoadingAlert()
//           
//            networkUtility.generateIPList(ipaddress: ipAddress) { ipList in
//                self.deviceListVeriable.checkingapilist = ipList
//                print("IP Address: \(self.deviceListVeriable.checkingapilist)")
//                
//                let ipList = self.deviceListVeriable.checkingapilist
//                let deviceListManager = DeviceListManager(ipList: ipList)
//                deviceListManager.checkAllConnections(port: 9100, timeout: 0.1) { connectedIPs in
//                    if connectedIPs.isEmpty
//                    {
//                       print("Emptyggg")
//                        //self.tableView.isHidden =  true
//                        self.checkTimer?.invalidate()
//                        self.checkTimer = nil
//                        self.empty_count += 1
//                        print("empty_count  \( self.empty_count)")
//                        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
//                            if self.empty_count > 1
//                            {
//                                
//                            }
//                            else{
//                                self.dismissloading()
//                            }
//                        }
//                       
//                    }
//                    else {
//                        print("Connected IPs: \(connectedIPs)")
//                        let uniqueIPs = self.removeDuplicates(from: connectedIPs)
//                        print("uniqueIPs IPs: \(uniqueIPs)")
//                        var connectedIPs: [String] = uniqueIPs
//                       self.connectToIPAddresses(ips: connectedIPs)
//                        self.checkTimer?.invalidate()
//                        self.checkTimer = nil
//                    }
//                    
//                }
//
//            }
//        } else {
//            print("Could not retrieve IP address")
//            checkTimer?.invalidate()
//                        checkTimer = nil
//           self.dismissloading()
//        }
//        
//    }
//    func removeDuplicates(from ips: [String]) -> [String] {
//        var uniqueIPs = [String]()
//        var seen = Set<String>()
//        
//        for ip in ips {
//            if !seen.contains(ip) {
//                seen.insert(ip)
//                uniqueIPs.append(ip)
//            }
//        }
//        
//        return uniqueIPs
//    }
//    var empty_count = 0
//    var dismisssss = 0 ;
//    var selectedIndexPaths = Set<IndexPath>()
//    let operationPerformedKey = "hasOperationBeenPerformed"
//    func performOperationIfNeeded() {
//           
//                
//                if let datafrominout = retrieveTextFromUserDefaults(key: saevdatainputmanully) {
//                    checkTimer?.invalidate()
//                                checkTimer = nil
//                    print("JJJJJJJJ\(datafrominout)")
//                    let key = "deviceuuiddot"
//                    if let datafrominout = retrieveTextFromUserDefaults(key: saevdatainputmanully) {
//                        if let targetip = retrieveTextFromUserDefaults(key: key) {
//                            let device2 = DeviceListVeriable.DeviceInfo(
//                                wifiName: "Grozziie",
//                                wifiUUID: "WifiUUId",
//                                wifiID: "ID2",
//                                ipAddress: targetip,
//                                macAddress: "00:11:22:33:44:66",
//                                deviceModel: "Grozziie"
//                            )
//                            self.deviceListVeriable.deviceList.append(device2)
//                            DispatchQueue.main.async {
//                                self.tableView.reloadData()
//                                
//                               
//                            }
//                            deleteKeyFromUserDefaults(key : "saevdatainputmanully")
//                            
//                        }
//                    }
//                }
//           
//        }
//    var checking  = 0
//    func connectToIPAddresses(ips: [String], index: Int = 0) {
//        guard index < ips.count else {
//            print("All IPs have been processed.")
//            if checking == 0 {
//                print("KKKKAAAA")
//                self.dismisssss += 1
//                searchingip()
//                //self.dismissloading()
//                
//                self.checking = 1
//            }
//        
//            return
//        }
//        
//        let ip = ips[index]
//
//        let manager = TCPConnectionManager(host: ip, port: 9100)
//        var responseReceived = false
//        
//        manager.connect(timeout: 2) { result in
//            switch result {
//            case .success:
//                print("Connection established to \(ip)")
//                let bytes: [UInt8] = [0x1B, 0x0B, 0x11, 0x0B]
//                let data = Data(bytes)
//                
//                manager.send(data: data) { error in
//                    if let error = error {
//                        print("Failed to send data to \(ip): \(error)")
//                        manager.disconnect()
//                        
//                    } else {
//                        print("Data sent successfully to \(ip)  \(index) \(ips.count)")
//                        DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
//                            if !responseReceived {
//                                 if index < ips.count
//                                {
//                                     manager.disconnect()
//                                     print("responseReceived")
//                                     if self.checking == 1{
//                                         self.dismissloading()
//                                     }
//                                     
//                                     
//                                 }
//                                else{
//                                    manager.disconnect()
//                                    self.connectToIPAddresses(ips: ips, index: index + 1)
//                                }
//                                
//                            }
//                            //self.dismissloading()
//                        }
//                    }
//                }
//                
//                manager.receive { data, error in
//                    if let error = error {
//                        print("Failed to receive data from \(ip): \(error)")
//                        
//                       
//                            manager.disconnect()
//                        
//                        
//                    } else if let data = data {
//                        responseReceived = true
//                        print("Received data from \(ip): \(String(data: data, encoding: .utf8) ?? "")")
//                        var response  = String(data: data, encoding: .utf8) ?? ""
//                                         let components = response.components(separatedBy: "\u{0B}")
//                                                        let wifiName = components[1]
//                                                        let WifiUUId = components[2]
//                                                        let wifiID = components[3]
//                                                        let ipAddress = components[4]
//                                                        let macAddress = components[5]
//                                                        let deviceModel = components[6]
//                        print("\nresponse")
//                        
//                                                         
//                            print("\nabddddddddddd")
//                            print(wifiID)
//                            print(self.deviceListVeriable.deviceList.first?.ipAddress)
//                            var flag = 0
//                            for i in 0..<self.deviceListVeriable.deviceList.count {
//                                // Access each element using the index 'i'
//                                let device = self.deviceListVeriable.deviceList[i]
//                                // Perform operations with 'device'
//                                print(device.ipAddress)  // Example of accessing a property
//                                if(wifiID==device.ipAddress)
//                                {
//                                    flag = 1
//                                    break;
//                                }
//                            }
//                            
//                            if(flag==1)
//                            {
//                                
//                            }else
//                            {
//                                let device2 = DeviceListVeriable.DeviceInfo(
//                                    wifiName: wifiName,
//                                    wifiUUID: WifiUUId,
//                                    wifiID: "ID2",
//                                    ipAddress: wifiID,
//                                    macAddress: "00:11:22:33:44:66",
//                                    deviceModel: macAddress
//                                )
//                                
//                                
//                               
//                                DispatchQueue.main.async  {
//                                    self.deviceListVeriable.deviceList.append(device2)
//                                    print("AAASSSSSSSSSSSS \(self.deviceListVeriable.deviceList)")
//                                    print("tableView reload data")
//                                    self.tableView.reloadData()
//                                   
//                                }
//                            }
//                                                             
//                                                             
//                                                             
//                                                             
//
//                                                         }
//                       
//                        manager.disconnect()
//                    
//                        self.connectToIPAddresses(ips: ips, index: index + 1)
//                    
//                        
//                    
//                }
//            case .failure(let error):
//                print("Failed to connect to \(ip): \(error)")
//                manager.disconnect()
//                
//            }
//            
//            // Proceed to the next IP address after handling the current one
//            
//        }
//    }
//    
//}
////192.168.1.244
//
//  DotDeviceListController.swift
//  Runner
//
//  Created by sang on 29/6/24.
//

import UIKit
protocol  CheckingStatusofActiviotydelegate : AnyObject{
    func didDismissDotDeviceListController()
}
class DotDeviceListController: UIViewController,UIScrollViewDelegate,UITableViewDataSource,
                                UITableViewDelegate,FetchAllModelInfoCallback{
   
    
    weak var delegate: CheckingStatusofActiviotydelegate?
    
    func onModelInfoListFetched(modelNoList: [String], dotPrinterList: [String], defaultHeightList: [String]) {
        self.deviceListVeriable.modelNoList = modelNoList
    }
    
    let connectionDeviceLabel = UILabel()
    let passwordTextField = UITextField()
    var printButton = UIButton(type: .system)
    let contractView = UIView()
    let usernameTextField = UITextField()
    let networkUtility = NetworkUtility()
    let deviceListVeriable = DeviceListVeriable()
    let languageFile = LanguageFile()
    let scrollView: UIScrollView = {
            let scrollView = UIScrollView()
            scrollView.translatesAutoresizingMaskIntoConstraints = false
            return scrollView
        }()
    
     let toolbar = UIToolbar()
    let tableView = UITableView()
    var presentedAlert: UIAlertController?
    func deleteTextFromUserDefaults(key: String) {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: key)
        // Synchronize to persist the data immediately (optional, as it's automatically done periodically)
        defaults.synchronize()
    }
    let saevdatainputmanully = "saevdatainputmanully"
    //deleteTextFromUserDefaults(key: "sampleKey")
    var checkTimer: Timer?
    var isfalied = 0
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(handleShowLoadingAlert(_:)), name: Notification.Name("ShowLoadingAlert"), object: nil)
        self.selectedIndexPaths.removeAll()
       uipartsetup()
       
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        
        
             
          
            checkTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
             //  print("KKKKKK")
                self?.performOperationIfNeeded()
                    }
        DispatchQueue.main.async  {
       
            print("tableView reload data")
            self.tableView.reloadData()
            
           
        }
   
        DispatchQueue.global(qos: .background).async {
 
                self.searchingip()  // 让页面先加载出来，再执行 IP 搜索
            
        }
           
         
           
        
        
    }
//    @objc func handleShowLoadingAlert(_ notification: Notification) {
//        if let ip = notification.userInfo?["ip"] as? String {
//            showLoadingAlert(ip: ip)
//        }
//    }
    @objc func handleShowLoadingAlert(_ notification: Notification) {
        DispatchQueue.main.async {
       
            if let ip = notification.userInfo?["ip"] as? String {
                print("ip geng xin"+ip)
                DispatchQueue.main.async {
                    self.showLoadingAlert(ip:ip)
                }
            }
        }
    }

    func searchingip(){
        if let ipAddress = networkUtility.getIPAddress() {
            checkTimer?.invalidate()
            checkTimer = nil
      
            DispatchQueue.main.async {
                self.dismissloading()
                self.showLoadingAlert(ip:"1")
            }
        
           
            networkUtility.generateIPList(ipaddress: ipAddress) { ipList in
                self.deviceListVeriable.checkingapilist = ipList
                print("IP Address: \(self.deviceListVeriable.checkingapilist)")
                
                let ipList = self.deviceListVeriable.checkingapilist
                let deviceListManager = DeviceListManager(ipList: ipList)
                let connectedIPs = deviceListManager.checkAllConnections(port: 9100, timeout: 0.15)
                
                 if connectedIPs.isEmpty
                 {
                    print("Empty")
                     DispatchQueue.main.async {
                                             self.dismissloading()
                                         }
                 }
                 else {
                     print("Connected IPs: \(connectedIPs)")
                     var connectedIPs: [String] = connectedIPs
                    self.connectToIPAddresses(ips: connectedIPs)
                 }
//                deviceListManager.checkAllConnections(port: 9100, timeout: 0.3) { connectedIPs in
//                    if connectedIPs.isEmpty
//                    {
//                       print("Emptyggg")
//                        //self.tableView.isHidden =  true
//                        self.checkTimer?.invalidate()
//                        self.checkTimer = nil
//                        self.empty_count += 1
//                        print("empty_count  \( self.empty_count)")
//                        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
//                            if self.empty_count > 1
//                            {
//
//                            }
//                            else{
//                                self.dismissloading()
//                            }
//                        }
//
//                    }
//                    else {
//                        print("Connected IPs: \(connectedIPs)")
//                        let uniqueIPs = self.removeDuplicates(from: connectedIPs)
//                        print("uniqueIPs IPs: \(uniqueIPs)")
//                        var connectedIPs: [String] = uniqueIPs
//                       self.connectToIPAddresses(ips: connectedIPs)
//                        self.checkTimer?.invalidate()
//                        self.checkTimer = nil
//                    }
//
//                }

            }
        } else {
            print("Could not retrieve IP address")
            checkTimer?.invalidate()
                        checkTimer = nil
            DispatchQueue.main.async {
                                    self.dismissloading()
                                }
        }
        
    }
//    func searchingip() {
//        if let ipAddress = networkUtility.getIPAddress() {
//            DispatchQueue.main.async {
//                self.showLoadingAlert() // 先让 LoadingAlert 显示出来
//            }
//
//            // 在后台线程执行 IP 搜索
//            DispatchQueue.global(qos: .background).async {
//                self.checkTimer?.invalidate()
//                self.checkTimer = nil
//
//                self.networkUtility.generateIPList(ipaddress: ipAddress) { ipList in
//
//                        self.deviceListVeriable.checkingapilist = ipList
//                        print("IP Address: \(self.deviceListVeriable.checkingapilist)")
//
//                        let ipList = self.deviceListVeriable.checkingapilist
//                        let deviceListManager = DeviceListManager(ipList: ipList)
//
//                        // 在后台检查所有连接
//
//                            let connectedIPs = deviceListManager.checkAllConnections(port: 9100, timeout: 0.3)
//
//                            DispatchQueue.main.async {
//                                if connectedIPs.isEmpty {
//                                    print("Empty")
//                                    self.dismissloading()  // 关闭 Loading
//                                } else {
//                                    print("Connected IPs: \(connectedIPs)")
//                                    self.connectToIPAddresses(ips: connectedIPs)
//                                }
//                            }
//
//
//                }
//            }
//        } else {
//            print("Could not retrieve IP address")
//            DispatchQueue.main.async {
//                self.dismissloading()
//            }
//        }
//    }

    func removeDuplicates(from ips: [String]) -> [String] {
        var uniqueIPs = [String]()
        var seen = Set<String>()
        
        for ip in ips {
            if !seen.contains(ip) {
                seen.insert(ip)
                uniqueIPs.append(ip)
            }
        }
        
        return uniqueIPs
    }
    var empty_count = 0
    var dismisssss = 0 ;
    var selectedIndexPaths = Set<IndexPath>()
    let operationPerformedKey = "hasOperationBeenPerformed"
    func performOperationIfNeeded() {
           
                
                if let datafrominout = retrieveTextFromUserDefaults(key: saevdatainputmanully) {
                    checkTimer?.invalidate()
                                checkTimer = nil
                    print("JJJJJJJJ\(datafrominout)")
                    let key = "deviceuuiddot"
                    if let datafrominout = retrieveTextFromUserDefaults(key: saevdatainputmanully) {
                        if let targetip = retrieveTextFromUserDefaults(key: key) {
                            let device2 = DeviceListVeriable.DeviceInfo(
                                wifiName: "Grozziie",
                                wifiUUID: "WifiUUId",
                                wifiID: "ID2",
                                ipAddress: targetip,
                                macAddress: "00:11:22:33:44:66",
                                deviceModel: "Grozziie"
                            )
                            self.deviceListVeriable.deviceList.append(device2)
                            DispatchQueue.main.async {
                                self.tableView.reloadData()
                                
                               
                            }
                            deleteKeyFromUserDefaults(key : "saevdatainputmanully")
                            
                        }
                    }
                }
           
        }
    var checking  = 0
    func connectToIPAddresses(ips: [String], index: Int = 0) {
        
        let ip = ips[index]

        let manager = TCPConnectionManager(host: ip, port: 9100)
        var responseReceived = false
        
        manager.connect(timeout: 6) { result in
            switch result {
            case .success:
                print("Connection established to \(ip)")
                let bytes: [UInt8] = [0x1B, 0x0B, 0x11, 0x0B]
                let data = Data(bytes)
                
                manager.send(data: data) { error in
                    if let error = error {
                        print("Failed to send data to \(ip): \(error)")
                        manager.disconnect()
                        
                    } else {
                        print("Data sent successfully to \(ip)  \(index) \(ips.count)")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
                            if !responseReceived {
                                 if index < ips.count
                                {
                                     manager.disconnect()
                                     print("responseReceived")
                                     if self.checking == 1{
                                         self.dismissloading()
                                     }
                                     
                                     
                                 }
                                else{
                                    manager.disconnect()
                                    self.connectToIPAddresses(ips: ips, index: index + 1)
                                }
                                
                            }
                            //self.dismissloading()
                        }
                    }
                }
                
                manager.receive { data, error in
                    if let error = error {
                        print("Failed to receive data from \(ip): \(error)")
                        
                       
                            manager.disconnect()
                        
                        
                    } else if let data = data {
                        responseReceived = true
                        print("Received data from \(ip): \(String(data: data, encoding: .utf8) ?? "")")
                        var response  = String(data: data, encoding: .utf8) ?? ""
                                         let components = response.components(separatedBy: "\u{0B}")
                                                        let wifiName = components[1]
                                                        let WifiUUId = components[2]
                                                        let wifiID = components[3]
                                                        let ipAddress = components[4]
                                                        let macAddress = components[5]
                                                        let deviceModel = components[6]
                        print("\nresponse")
                        
                                                         
                            print("\nabddddddddddd")
                            print(wifiID)
                            print(self.deviceListVeriable.deviceList.first?.ipAddress)
                            var flag = 0
                            for i in 0..<self.deviceListVeriable.deviceList.count {
                                // Access each element using the index 'i'
                                let device = self.deviceListVeriable.deviceList[i]
                                // Perform operations with 'device'
                                print(device.ipAddress)  // Example of accessing a property
                                if(wifiID==device.ipAddress)
                                {
                                    flag = 1
                                    break;
                                }
                            }
                            
                            if(flag==1)
                            {
                                
                            }else
                            {
                                let device2 = DeviceListVeriable.DeviceInfo(
                                    wifiName: wifiName,
                                    wifiUUID: WifiUUId,
                                    wifiID: "ID2",
                                    ipAddress: wifiID,
                                    macAddress: "00:11:22:33:44:66",
                                    deviceModel: macAddress
                                )
                                
                                
                               
                                DispatchQueue.main.async  {
                                    self.deviceListVeriable.deviceList.append(device2)
                                    print("AAASSSSSSSSSSSS \(self.deviceListVeriable.deviceList)")
                                    print("tableView reload data")
                                    self.tableView.reloadData()
                                   
                                }
                            }
                                                             
                                                             
                                                             
                                                             

                                                         }
                       
                        manager.disconnect()
                        let angenlindex = index + 1
                        if angenlindex >= ips.count
                        {
                            self.dismissloading()
                        }
                        else
                        {
                            self.connectToIPAddresses(ips: ips, index: angenlindex)
                        }
                        
                    
                        
                    
                }
            case .failure(let error):
                print("Failed to connect to \(ip): \(error)")
                manager.disconnect()
                self.dismissloading()
                
            }
            
            // Proceed to the next IP address after handling the current one
            
        }
    }
    func connectToIPAddresses_Cancel(ips: [String], index: Int = 0) {
        guard index < ips.count else {
            print("All IPs have been processed.")
            if checking == 0 {
                print("KKKKAAAA")
                self.dismisssss += 1
                searchingip()
                //self.dismissloading()
                
                self.checking = 1
            }
        
            return
        }
        
        let ip = ips[index]

        let manager = TCPConnectionManager(host: ip, port: 9100)
        var responseReceived = false
        
        manager.connect(timeout: 2) { result in
            switch result {
            case .success:
                print("Connection established to \(ip)")
                let bytes: [UInt8] = [0x1B, 0x0B, 0x11, 0x0B]
                let data = Data(bytes)
                
                manager.send(data: data) { error in
                    if let error = error {
                        print("Failed to send data to \(ip): \(error)")
                        manager.disconnect()
                        
                    } else {
                        print("Data sent successfully to \(ip)  \(index) \(ips.count)")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
                            if !responseReceived {
                                 if index < ips.count
                                {
                                     manager.disconnect()
                                     print("responseReceived")
                                     if self.checking == 1{
                                         self.dismissloading()
                                     }
                                     
                                     
                                 }
                                else{
                                    manager.disconnect()
                                    self.connectToIPAddresses(ips: ips, index: index + 1)
                                }
                                
                            }
                            //self.dismissloading()
                        }
                    }
                }
                
                manager.receive { data, error in
                    if let error = error {
                        print("Failed to receive data from \(ip): \(error)")
                        
                       
                            manager.disconnect()
                        
                        
                    } else if let data = data {
                        responseReceived = true
                        print("Received data from \(ip): \(String(data: data, encoding: .utf8) ?? "")")
                        var response  = String(data: data, encoding: .utf8) ?? ""
                                         let components = response.components(separatedBy: "\u{0B}")
                                                        let wifiName = components[1]
                                                        let WifiUUId = components[2]
                                                        let wifiID = components[3]
                                                        let ipAddress = components[4]
                                                        let macAddress = components[5]
                                                        let deviceModel = components[6]
                        print("\nresponse")
                        
                                                         
                            print("\nabddddddddddd")
                            print(wifiID)
                            print(self.deviceListVeriable.deviceList.first?.ipAddress)
                            var flag = 0
                            for i in 0..<self.deviceListVeriable.deviceList.count {
                                // Access each element using the index 'i'
                                let device = self.deviceListVeriable.deviceList[i]
                                // Perform operations with 'device'
                                print(device.ipAddress)  // Example of accessing a property
                                if(wifiID==device.ipAddress)
                                {
                                    flag = 1
                                    break;
                                }
                            }
                            
                            if(flag==1)
                            {
                                
                            }else
                            {
                                let device2 = DeviceListVeriable.DeviceInfo(
                                    wifiName: wifiName,
                                    wifiUUID: WifiUUId,
                                    wifiID: "ID2",
                                    ipAddress: wifiID,
                                    macAddress: "00:11:22:33:44:66",
                                    deviceModel: macAddress
                                )
                                
                                
                               
                                DispatchQueue.main.async  {
                                    self.deviceListVeriable.deviceList.append(device2)
                                    print("AAASSSSSSSSSSSS \(self.deviceListVeriable.deviceList)")
                                    print("tableView reload data")
                                    self.tableView.reloadData()
                                   
                                }
                            }
                                                             
                                                             
                                                             
                                                             

                                                         }
                       
                        manager.disconnect()
                    
                        self.connectToIPAddresses(ips: ips, index: index + 1)
                    
                        
                    
                }
            case .failure(let error):
                print("Failed to connect to \(ip): \(error)")
                manager.disconnect()
                self.dismissloading()
                
            }
            
            // Proceed to the next IP address after handling the current one
            
        }
    }
    
}
//192.168.1.244
