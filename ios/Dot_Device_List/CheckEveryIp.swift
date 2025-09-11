////
////  CheckEveryIp.swift
////  Runner
////
////  Created by Tht on 6/30/24.
////
//
//import Foundation
//
//import Foundation
//import Network
//
//class SimpleTCPConnectionChecker {
//    private var connection: NWConnection?
//    private let host: NWEndpoint.Host
//    private let port: NWEndpoint.Port
//
//    init(host: String, port: UInt16) {
//        self.host = NWEndpoint.Host(host)
//        self.port = NWEndpoint.Port(integerLiteral: port)
//    }
//
//    func checkConnection(timeout: TimeInterval, completion: @escaping (Result<Void, Error>) -> Void) {
//        let parameters = NWParameters.tcp
//        let endpoint = NWEndpoint.hostPort(host: host, port: port)
//        connection = NWConnection(to: endpoint, using: parameters)
//
//        guard let connection = connection else {
//            completion(.failure(NSError(domain: "SimpleTCPConnectionChecker", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create connection"])))
//            return
//        }
//
//        connection.stateUpdateHandler = { newState in
//            switch newState {
//            case .ready:
//                print("Connected successfully \(self.host)")
//               self.cancel()
//                completion(.success(()))
//            case .failed(let error):
//                print("Failed to connect: \(error)")
//                self.cancel()
//                completion(.failure(error))
//            default:
//                break
//            }
//        }
//
//        connection.start(queue: .global())
//
//        let timeoutDispatchTime = DispatchTime.now() + timeout
//        DispatchQueue.global().asyncAfter(deadline: timeoutDispatchTime) {
//            if connection.state != .ready {
//                connection.cancel()
//                print("Connection timed out")
//                completion(.failure(NSError(domain: "SimpleTCPConnectionChecker", code: -2, userInfo: [NSLocalizedDescriptionKey: "Connection timed out"])))
//            }
//        }
//    }
//    func cancel()
//    {
//        connection?.cancel()
//        connection = nil
//    }
//   
//}
//
//// Example usage
//class DeviceListManager {
//    var checkingapilist: [String]
//    private var connectedIPs: [String] = []
//    private var connectionCheckers: [SimpleTCPConnectionChecker] = []
//    
//
//    init(ipList: [String]) {
//        self.checkingapilist = ipList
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
//    func checkAllConnections(port: UInt16, timeout: TimeInterval, completion: @escaping ([String]) -> Void) {
//        checkConnectionRecursive(ipList: checkingapilist, port: port, timeout: timeout) {
//            
//            completion(self.removeDuplicates(from: self.connectedIPs))
//        }
//    }
//    func cancelAllConnections() {
//           connectionCheckers.forEach { $0.cancel() }
//           connectionCheckers.removeAll()
//           connectedIPs.removeAll()
//       }
//
//    private func checkConnectionRecursive(ipList: [String], port: UInt16, timeout: TimeInterval, completion: @escaping () -> Void) {
//        guard !ipList.isEmpty else {
//            DispatchQueue.main.async {
//                print("Finished checking all IP addresses")
//                completion()
//                self.cancelAllConnections()
//                
//                   }
//            return
//            
//        }
//
//        var remainingIPList = ipList
//        let currentIP = remainingIPList.removeFirst()
//
//        let checker = SimpleTCPConnectionChecker(host: currentIP, port: port)
//       // connectionCheckers.append(checker)
//        checker.checkConnection(timeout: timeout) { result in
//            switch result {
//            case .success:
//                print("Connection check succeeded for IP: \(currentIP)")
//                self.connectedIPs.append(currentIP)
//                
//                
//                
//            case .failure(let error):
//                print("Connection check failed for IP: \(currentIP) - \(error.localizedDescription)")
//            }
//
//            // Recursively check the next IP in the list
//            self.checkConnectionRecursive(ipList: remainingIPList, port: port, timeout: timeout, completion: completion)
//        }
//    }
//}
////
////  CheckEveryIp.swift
////  Runner
////
////  Created by Tht on 6/30/24.
////
//
//import Foundation
//
//import Foundation
//import Network
//
//class SimpleTCPConnectionChecker {
//    private var connection: NWConnection?
//    private let host: NWEndpoint.Host
//    private let port: NWEndpoint.Port
//
//    init(host: String, port: UInt16) {
//        self.host = NWEndpoint.Host(host)
//        self.port = NWEndpoint.Port(integerLiteral: port)
//    }
//
//    func checkConnection(timeout: TimeInterval, completion: @escaping (Result<Void, Error>) -> Void) {
//        let parameters = NWParameters.tcp
//        let endpoint = NWEndpoint.hostPort(host: host, port: port)
//        connection = NWConnection(to: endpoint, using: parameters)
//
//        guard let connection = connection else {
//            completion(.failure(NSError(domain: "SimpleTCPConnectionChecker", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create connection"])))
//            return
//        }
//
//        connection.stateUpdateHandler = { newState in
//            switch newState {
//            case .ready:
//                print("Connected successfully \(self.host)")
//               self.cancel()
//                completion(.success(()))
//            case .failed(let error):
//                print("Failed to connect: \(error)")
//                self.cancel()
//                completion(.failure(error))
//            default:
//                break
//            }
//        }
//
//        connection.start(queue: .global())
//
//        let timeoutDispatchTime = DispatchTime.now() + timeout
//        DispatchQueue.global().asyncAfter(deadline: timeoutDispatchTime) {
//            if connection.state != .ready {
//                connection.cancel()
//                print("Connection timed out")
//                completion(.failure(NSError(domain: "SimpleTCPConnectionChecker", code: -2, userInfo: [NSLocalizedDescriptionKey: "Connection timed out"])))
//            }
//        }
//    }
//    func cancel()
//    {
//        connection?.cancel()
//        connection = nil
//    }
//
//}
//
//// Example usage
//class DeviceListManager {
//    var checkingapilist: [String]
//    private var connectedIPs: [String] = []
//    private var connectionCheckers: [SimpleTCPConnectionChecker] = []
//
//
//    init(ipList: [String]) {
//        self.checkingapilist = ipList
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
//    func checkAllConnections(port: UInt16, timeout: TimeInterval, completion: @escaping ([String]) -> Void) {
//        checkConnectionRecursive(ipList: checkingapilist, port: port, timeout: timeout) {
//
//            completion(self.removeDuplicates(from: self.connectedIPs))
//        }
//    }
//    func cancelAllConnections() {
//           connectionCheckers.forEach { $0.cancel() }
//           connectionCheckers.removeAll()
//           connectedIPs.removeAll()
//       }
//
//    private func checkConnectionRecursive(ipList: [String], port: UInt16, timeout: TimeInterval, completion: @escaping () -> Void) {
//        guard !ipList.isEmpty else {
//            DispatchQueue.main.async {
//                print("Finished checking all IP addresses")
//                completion()
//                self.cancelAllConnections()
//
//                   }
//            return
//
//        }
//
//        var remainingIPList = ipList
//        let currentIP = remainingIPList.removeFirst()
//
//        let checker = SimpleTCPConnectionChecker(host: currentIP, port: port)
//       // connectionCheckers.append(checker)
//        checker.checkConnection(timeout: timeout) { result in
//            switch result {
//            case .success:
//                print("Connection check succeeded for IP: \(currentIP)")
//                self.connectedIPs.append(currentIP)
//
//
//
//            case .failure(let error):
//                print("Connection check failed for IP: \(currentIP) - \(error.localizedDescription)")
//            }
//
//            // Recursively check the next IP in the list
//            self.checkConnectionRecursive(ipList: remainingIPList, port: port, timeout: timeout, completion: completion)
//        }
//    }
//}
//===========================================22222222222
//import Foundation
//import Network
//
//class SimpleTCPConnectionChecker {
//    private var connection: NWConnection?
//    private let host: NWEndpoint.Host
//    private let port: NWEndpoint.Port
//
//    init(host: String, port: UInt16) {
//        self.host = NWEndpoint.Host(host)
//        self.port = NWEndpoint.Port(integerLiteral: port)
//    }
//
//    func checkConnection(timeout: TimeInterval, completion: @escaping (Result<Void, Error>) -> Void) {
//        let parameters = NWParameters.tcp
//        let endpoint = NWEndpoint.hostPort(host: host, port: port)
//        connection = NWConnection(to: endpoint, using: parameters)
//
//        guard let connection = connection else {
//            completion(.failure(NSError(domain: "SimpleTCPConnectionChecker", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create connection"])))
//            return
//        }
//
//        connection.stateUpdateHandler = { newState in
//            switch newState {
//            case .ready:
//                // 连接成功，执行操作
//                print("成功连接到 \(self.host)")
//                self.cancel()
//                completion(.success(()))  // 表示连接成功
//            case .failed(let error):
//                // 连接失败，执行操作
//                print("连接失败: \(error)")
//                self.cancel()
//                completion(.failure(error))  // 表示连接失败
//            default:
//                break
//            }
//        }
//
//        connection.start(queue: .global())
//
//        // 设置超时
//        let timeoutDispatchTime = DispatchTime.now() + timeout
//        DispatchQueue.global().asyncAfter(deadline: timeoutDispatchTime) {
//            if connection.state != .ready {
//                connection.cancel()
//                print("连接超时")
//                completion(.failure(NSError(domain: "SimpleTCPConnectionChecker", code: -2, userInfo: [NSLocalizedDescriptionKey: "连接超时"])))
//            }
//        }
//    }
//
//    func cancel() {
//        connection?.cancel()
//        connection = nil
//    }
//}
//
//class DeviceListManager {
//    var checkingapilist: [String]
//    private var connectedIPs: [String] = []
//
//    init(ipList: [String]) {
//        self.checkingapilist = ipList
//    }
//
//    func removeDuplicates(from ips: [String]) -> [String] {
//        return Array(Set(ips))
//    }
//
//    func checkAllConnections(port: UInt16, timeout: TimeInterval, completion: @escaping ([String]) -> Void) {
//        checkConnectionSequentially(ipList: checkingapilist, port: port, timeout: timeout) {
//            completion(self.removeDuplicates(from: self.connectedIPs))
//        }
//    }
//
//    // 递归检查每个 IP 地址
//    private func checkConnectionSequentially(ipList: [String], port: UInt16, timeout: TimeInterval, completion: @escaping () -> Void) {
//        guard !ipList.isEmpty else {
//            DispatchQueue.main.async {
//                print("所有 IP 地址检查完毕")
//                completion()
//            }
//            return
//        }
//
//        let currentIP = ipList[0]
//        let remainingIPList = Array(ipList.dropFirst()) // 获取下一个要检查的 IP 地址
//
//        let checker = SimpleTCPConnectionChecker(host: currentIP, port: port)
//        checker.checkConnection(timeout: timeout) { result in
//            switch result {
//            case .success:
//                print("连接成功：\(currentIP)")
//                self.connectedIPs.append(currentIP)
//            case .failure(let error):
//                print("连接失败：\(currentIP) - \(error.localizedDescription)")
//            }
//
//            // 递归检查下一个 IP 地址
//            self.checkConnectionSequentially(ipList: remainingIPList, port: port, timeout: timeout, completion: completion)
//        }
//    }
//}
//==============================3333333333333
import Foundation
import Network

class SimpleTCPConnectionChecker {
    private var connection: NWConnection?
    private let host: NWEndpoint.Host
    private let port: NWEndpoint.Port

    init(host: String, port: UInt16) {
        self.host = NWEndpoint.Host(host)
        self.port = NWEndpoint.Port(integerLiteral: port)
    }

    // 同步方法，连接时阻塞当前线程
    func checkConnection(timeout: TimeInterval) -> Result<Void, Error> {
        let parameters = NWParameters.tcp
        let endpoint = NWEndpoint.hostPort(host: host, port: port)
        connection = NWConnection(to: endpoint, using: parameters)

        guard let connection = connection else {
            return .failure(NSError(domain: "SimpleTCPConnectionChecker", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create connection"]))
        }

        let semaphore = DispatchSemaphore(value: 0)  // 使用信号量来阻塞线程

        var result: Result<Void, Error> = .failure(NSError(domain: "SimpleTCPConnectionChecker", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown error"]))

        connection.stateUpdateHandler = { newState in
            switch newState {
            case .ready:
                print("成功连接到 \(self.host)")
                result = .success(())
                //self.cancel()
                //usleep(100 * 1000)
                //semaphore.signal()  // 解除阻塞
            case .failed(let error):
                print("连接失败L: \(error)")
                result = .failure(error)
                //self.cancel()
                //usleep(100 * 1000)
                //semaphore.signal()  // 解除阻塞
            default:
                break
            }
        }

        connection.start(queue: .global())

        // 设置超时
        DispatchQueue.global().asyncAfter(deadline: .now() + timeout) {
            let error_Connect = ""
            if connection.state != .ready {
                connection.cancel()
                print("连接超时")
                result = .failure(NSError(domain: "SimpleTCPConnectionChecker", code: -2, userInfo: [NSLocalizedDescriptionKey: "连接超时"]))
                semaphore.signal()  // 解除阻塞
                
            }
            else
            {
                connection.cancel()
                semaphore.signal()  // 解除阻塞
            }
        }

        semaphore.wait()  // 阻塞直到连接完成或超时

        return result
    }

    func cancel() {
        connection?.cancel()
        connection = nil
    }
}

class DeviceListManager {
    var checkingapilist: [String]
    private var connectedIPs: [String] = []

    init(ipList: [String]) {
        self.checkingapilist = ipList
    }

    func removeDuplicates(from ips: [String]) -> [String] {
        return Array(Set(ips))
    }

    // 同步检查所有连接
    func checkAllConnections(port: UInt16, timeout: TimeInterval) -> [String] {
        
        
        //        for ip in checkingapilist {
        //            let checker = SimpleTCPConnectionChecker(host: ip, port: port)
        //            let result = checker.checkConnection(timeout: timeout)
        //            switch result {
        //            case .success:
        //                print("连接成功：\(ip)")
        //                connectedIPs.append(ip)
        //            case .failure(let error):
        //                print("连接失败：\(ip) - \(error.localizedDescription)")
        //            }
        //        }
       
            var connectedIPs: [String] = []
            for ip in self.checkingapilist
            {
             
                    
                        var retryCount = 2  // 设置最大重试次数
                        var success = false
                        // 更新UI: 显示当前IP的加载提示
                        DispatchQueue.main.async {
                            NotificationCenter.default.post(name: Notification.Name("ShowLoadingAlert"), object: nil, userInfo: ["ip": ip])
                        }
                        // 使用递归来处理重试逻辑
                        while retryCount > 0 && !success {
                            let checker = SimpleTCPConnectionChecker(host: ip, port: port)
                            let result = checker.checkConnection(timeout: timeout)
                            
                            switch result {
                            case .success:
                                print("连接成功：\(ip)")
                                connectedIPs.append(ip)
                                success = true  // 连接成功，退出重试
                            case .failure(let error):
                                print("连接失败：\(ip) - \(error.localizedDescription)")
                                
                                retryCount -= 1  // 失败则减去重试次数
                                if retryCount > 0 {
                                    print("重新尝试连接：\(ip)，剩余重试次数：\(retryCount)")
                                    
                                    // 延时后再试，避免过快重试
                                    Thread.sleep(forTimeInterval: 0.05)  // 延时 100ms
                                    
                                }
                            }
                            
                        }
                        // 更新UI: 显示当前IP的加载提示
                        DispatchQueue.main.async {
                            NotificationCenter.default.post(name: Notification.Name("ShowLoadingAlert"), object: nil, userInfo: ["ip": ip])
                        }
                        // 如果重试完仍然失败，则打印相关信息
                        if !success {
                            print("连接失败，已重试\(2 - retryCount)次：\(ip)")
                        }
                    
                }
        return self.removeDuplicates(from: connectedIPs)
    
        
    }
}

//// 示例使用
//let ipList = (2...255).map { "192.168.1.\($0)" } // 生成从 192.168.1.2 到 192.168.1.255 的 IP 地址列表
//let manager = DeviceListManager(ipList: ipList)
//
//let connectedIPs = manager.checkAllConnections(port: 80, timeout: 5)
//print("连接成功的 IP 地址：\(connectedIPs)")



