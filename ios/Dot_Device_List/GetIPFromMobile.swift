//
//  GetIPFromMobile.swift
//  Runner
//
//  Created by sang on 29/6/24.
//

import Foundation
import Foundation

class NetworkUtility {

    func getIPAddress() -> String? {
        var address: String?
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0 else { return nil }
        guard let firstAddr = ifaddr else { return nil }
        for ifptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let interface = ifptr.pointee
            let addrFamily = interface.ifa_addr.pointee.sa_family
            if addrFamily == UInt8(AF_INET) || addrFamily == UInt8(AF_INET6) {
                let name = String(cString: interface.ifa_name)
                if name == "en0" {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(interface.ifa_addr, socklen_t(interface.ifa_addr.pointee.sa_len),
                                &hostname, socklen_t(hostname.count),
                                nil, socklen_t(0), NI_NUMERICHOST)
                    address = String(cString: hostname)
                }
            }
        }

        freeifaddrs(ifaddr)
        return address
    }
    func generateIPList(ipaddress : String!,callback: @escaping ([String]) -> Void) {
            var ipAddressArray: [String] = []
            var checkingapilist: [String] = []
        if !ipAddressArray.isEmpty{
            ipAddressArray.removeAll()
            checkingapilist.removeAll()
        }
             
        ipAddressArray.append(ipaddress)
        if !ipAddressArray.isEmpty {
            var   firstIpAddress = ipAddressArray[0]
            print("First IP address using subscript syntax: \(firstIpAddress)")
            var splitParts = firstIpAddress.split(separator: ".")
            if splitParts.count >= 4 {
                   splitParts.removeLast()
                   var  modifiedIpAddress = splitParts.joined(separator: ".")
                for i in 1...255 {
                    let newIpAddress = "\(modifiedIpAddress).\(i)"
                    if  firstIpAddress != newIpAddress
                    {
                       checkingapilist.append(newIpAddress)
                    }
                }
               } else {
                   print("The IP address does not have four parts.")
               }
        } else {
            print("The array is empty.")
        }
        if !checkingapilist.isEmpty {
                     
                       callback(checkingapilist)
                   } else {
                       callback([])
                   }
        
    }
}
