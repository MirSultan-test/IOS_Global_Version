//
//  DotDeviceListController.swift
//  Runner
//
//  Created by sang on 29/6/24.
//

import UIKit

class DotDeviceListController: UIViewController,UIScrollViewDelegate,UITableViewDataSource, UITableViewDelegate,FetchAllModelInfoCallback{
    func onModelInfoListFetched(modelNoList: [String], dotPrinterList: [String], defaultHeightList: [String]) {
        self.deviceListVeriable.modelNoList = modelNoList
    }
    
   
    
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
    override func viewDidLoad() {
        super.viewDidLoad()
       uipartsetup()
        
         if let ipAddress = networkUtility.getIPAddress() {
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
         
        
    }
    func connectToIPAddresses(ips: [String], index: Int = 0) {
        guard index < ips.count else {
            print("All IPs have been processed.")
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.dismissloading()
            }
            return
        }
        
        let ip = ips[index]
        let manager = TCPConnectionManager22(host: ip, port: 9100)
        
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
                        self.dismissloading()
                       
                    } else {
                        print("Data sent successfully to \(ip)")
                    }
                }
                
                manager.receive { data, error in
                    if let error = error {
                        print("Failed to receive data from \(ip): \(error)")
                        manager.disconnect()
                        self.dismissloading()
                        
                    } else if let data = data {
                        print("Received data from \(ip): \(String(data: data, encoding: .utf8) ?? "")")
                        var response  = String(data: data, encoding: .utf8) ?? ""
                                         let components = response.components(separatedBy: "\u{0B}")
                                                        let wifiName = components[1]
                                                        let WifiUUId = components[2]
                                                        let wifiID = components[3]
                                                        let ipAddress = components[4]
                                                        let macAddress = components[5]
                                                        let deviceModel = components[6]
                        if self.deviceListVeriable.modelNoList.contains(WifiUUId)
                                                         {
                                                             print("rpinter name : \(macAddress)")
                                                         }
                                                         else {
                                                             let device2 = DeviceListVeriable.DeviceInfo(
                                                                 wifiName: wifiName,
                                                                 wifiUUID: WifiUUId,
                                                                 wifiID: "ID2",
                                                                 ipAddress: wifiID,
                                                                 macAddress: "00:11:22:33:44:66",
                                                                 deviceModel: macAddress
                                                             )
                                                             self.deviceListVeriable.deviceList.append(device2)
                                                             DispatchQueue.main.async {
                                                                 self.tableView.reloadData()
                                                                 
                                                                
                                                             }
                                                             
                                                             

                                                         }
                        /*
                        
                         */
                        manager.disconnect()
                       
                        
                    }
                }
            case .failure(let error):
                print("Failed to connect to \(ip): \(error)")
                manager.disconnect()
                self.dismissloading()
               
            }
            
            // Proceed to the next IP address after handling the current one
            
                self.connectToIPAddresses(ips: ips, index: index + 1)
            
        }
    }
    
}
//192.168.1.244
