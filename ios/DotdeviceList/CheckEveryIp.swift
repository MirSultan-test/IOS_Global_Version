//
//  CheckEveryIp.swift
//  Runner
//
//  Created by Tht on 6/30/24.
//

import Foundation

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

    func checkConnection(timeout: TimeInterval, completion: @escaping (Result<Void, Error>) -> Void) {
        let parameters = NWParameters.tcp
        let endpoint = NWEndpoint.hostPort(host: host, port: port)
        connection = NWConnection(to: endpoint, using: parameters)

        guard let connection = connection else {
            completion(.failure(NSError(domain: "SimpleTCPConnectionChecker", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create connection"])))
            return
        }

        connection.stateUpdateHandler = { newState in
            switch newState {
            case .ready:
                print("Connected successfully")
                completion(.success(()))
            case .failed(let error):
                print("Failed to connect: \(error)")
                completion(.failure(error))
            default:
                break
            }
        }

        connection.start(queue: .global())

        let timeoutDispatchTime = DispatchTime.now() + timeout
        DispatchQueue.global().asyncAfter(deadline: timeoutDispatchTime) {
            if connection.state != .ready {
                connection.cancel()
                print("Connection timed out")
                completion(.failure(NSError(domain: "SimpleTCPConnectionChecker", code: -2, userInfo: [NSLocalizedDescriptionKey: "Connection timed out"])))
            }
        }
    }
    func cancel()
    {
        connection?.cancel()
        connection = nil
    }
   
}

// Example usage
class DeviceListManager {
    var checkingapilist: [String]
    private var connectedIPs: [String] = []
    private var connectionCheckers: [SimpleTCPConnectionChecker] = []
    

    init(ipList: [String]) {
        self.checkingapilist = ipList
    }

    func checkAllConnections(port: UInt16, timeout: TimeInterval, completion: @escaping ([String]) -> Void) {
        checkConnectionRecursive(ipList: checkingapilist, port: port, timeout: timeout) {
            completion(self.connectedIPs)
        }
    }
    func cancelAllConnections() {
           connectionCheckers.forEach { $0.cancel() }
           connectionCheckers.removeAll()
           connectedIPs.removeAll()
       }

    private func checkConnectionRecursive(ipList: [String], port: UInt16, timeout: TimeInterval, completion: @escaping () -> Void) {
        guard !ipList.isEmpty else {
            print("Finished checking all IP addresses")
            completion()
            cancelAllConnections()
            return
        }

        var remainingIPList = ipList
        let currentIP = remainingIPList.removeFirst()

        let checker = SimpleTCPConnectionChecker(host: currentIP, port: port)
        connectionCheckers.append(checker)
        checker.checkConnection(timeout: timeout) { result in
            switch result {
            case .success:
                print("Connection check succeeded for IP: \(currentIP)")
                self.connectedIPs.append(currentIP)
                
                
                
            case .failure(let error):
                print("Connection check failed for IP: \(currentIP) - \(error.localizedDescription)")
            }

            // Recursively check the next IP in the list
            self.checkConnectionRecursive(ipList: remainingIPList, port: port, timeout: timeout, completion: completion)
        }
    }
}
