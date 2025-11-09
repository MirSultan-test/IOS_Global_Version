//
//  CheckingStatus.swift
//  Runner
//
//  Created by Tht on 9/7/24.
//

import Foundation
import Network


extension DotPrinterFullyViewController{
    func checkingPrinteraliveornot(ipaddress: String, completion: @escaping ConnectionStatusCallback) {
        let host = NWEndpoint.Host(ipaddress)
        let port = NWEndpoint.Port(integerLiteral: 9100)
        let timeoutInterval: TimeInterval = 1
        let queue = DispatchQueue.global()
        let timeoutWorkItem = DispatchWorkItem { [weak self] in
            print("Connection timeout")
            self?.connection?.cancel()
            completion("0")
           
        }
        connection = NWConnection(host: host, port: port, using: .tcp)
        connection?.stateUpdateHandler = { [weak self] (newState) in
            switch newState {
            case .ready:
                print("Connected to \(host)")
                self?.connection?.cancel()
                timeoutWorkItem.cancel() // Cancel the timeout work item if connection is successful
                completion("1") // Invoke the completion handler with "Connected"
                
            case .failed(let error):
                print("Failed to connect: \(error)")
                
                
            case .preparing:
                print("Preparing")
                
            default:
                break
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + timeoutInterval, execute: timeoutWorkItem)
        connection?.start(queue: queue)
    }
}
