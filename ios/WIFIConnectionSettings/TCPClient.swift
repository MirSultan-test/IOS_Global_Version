//
//  TCPClient.swift
//  Runner
//
//  Created by Tht on 6/29/24.
//

import Foundation
import Network
import Foundation

class TCPClient {
    var connection: NWConnection?
    let queue = DispatchQueue(label: "TCPClientQueue")
    
    var connectedCallback: (() -> Void)?
    var preparedCallback: (() -> Void)?
    var timeoutCallback: (() -> Void)?
    var checkingcomplete: (() -> Void)?
    
    // Callback for when all connections are complete
    var allConnectionsCompleteCallback: (() -> Void)?
    
    // Array to store connected IP addresses
    private var connectedIPs: [String] = []
    
    // Callback to return the array of connected IP addresses
    var allConnectedIPsCallback: (([String]) -> Void)?
    
    func startConnection(to ipAddress: String, on port: UInt16, completion: @escaping (Bool) -> Void) {
        let host = NWEndpoint.Host(ipAddress)
        guard let nwPort = NWEndpoint.Port(rawValue: port) else {
            print("Invalid port number")
            completion(false)
            return
        }
        
        // Create the connection
        connection = NWConnection(host: host, port: nwPort, using: .tcp)
        
        connection?.stateUpdateHandler = { [weak self] newState in
            switch newState {
            case .ready:
                print("Connected to \(ipAddress) on port \(port)")
                self?.connectedCallback?()
                
                // Store the connected IP address
                self?.connectedIPs.append(ipAddress)
                
                // Call callback with updated array of connected IPs
                self?.checkinglastip(ipaddress: ipAddress)
                self?.allConnectedIPsCallback?(self?.connectedIPs ?? [])
                completion(true)
                
                
            case .failed(let error):
                print("Failed to connect: \(error)")
                if ipAddress.contains("255") {
                    self?.checkinglastip(ipaddress: ipAddress)
                }
                self?.prepareConnection()
                completion(false)
                
            case .preparing:
                self?.prepareConnection()
                print(ipAddress)
                self?.checkinglastip(ipaddress: ipAddress)
               
            case .cancelled:
                print("Connection cancelled")
                completion(false)
                
            default:
                break
            }
        }
        
        // Start the connection
        connection?.start(queue: .main)
        
        // Timeout mechanism
    }
    
    private func checkinglastip(ipaddress: String) {
        let components = ipaddress.split(separator: ".")
        if let lastComponent = components.last, lastComponent == "255" {
            self.checkingcomplete?()
            self.allConnectionsCompleteCallback?()
        }
    }
    
    private func prepareConnection() {
        // Placeholder for any additional setup
        preparedCallback?()
    }
    
    func disconnect() {
        connection?.cancel()
    }
    
    func sendData(completion: @escaping (Bool) -> Void) {
        guard let connection = connection, connection.state == .ready else {
            print("Connection is not ready")
            completion(false)
            return
        }
        
        let bytes: [UInt8] = [0x1B, 0x0B, 0x11, 0x0B]
        let data = Data(bytes)
        
        connection.send(content: data, completion: .contentProcessed({ sendError in
            if let error = sendError {
                print("Send error: \(error)")
                completion(false)
            } else {
                print("Data sent")
                completion(true)
            }
        }))
    }
    
    func receiveData(timeout: TimeInterval, completion: @escaping (Result<Data?, Error>) -> Void) {
        guard let connection = connection, connection.state == .ready else {
            print("Connection is not ready")
            
            return
        }
        print("KKKJJHJJJJ")
        let semaphore = DispatchSemaphore(value: 0)
        
        connection.receive(minimumIncompleteLength: 1, maximumLength: 1024) { data, context, isComplete, error in
            if let data = data, !data.isEmpty {
                let receivedString = String(data: data, encoding: .utf8)
                print("Received: \(receivedString ?? "nil")")
                completion(.success(data))
            } else if isComplete {
                print("Connection closed by the server")
                completion(.failure(NSError(domain: "ReceiveData", code: -1, userInfo: [NSLocalizedDescriptionKey: "Connection closed by the server"])))
            } else if let error = error {
                print("Receive error: \(error)")
                completion(.failure(error))
            } else {
                completion(.failure(NSError(domain: "ReceiveData", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown error"])))
            }
            
            semaphore.signal()
        }
    }
}
