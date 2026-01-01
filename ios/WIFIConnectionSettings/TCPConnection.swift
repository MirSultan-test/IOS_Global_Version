//
//  TCPConnection.swift
//  Runner
//
//  Created by Tht on 6/29/24.
//

import Foundation
//
//  TCPConnection.swift
//  Runner
//
//  Created by sang on 27/6/24.
//

import Foundation
import Network
import Foundation

class TCP_connectionchecking {
    var client: TCPClient
    let timeout: TimeInterval = 10
    
    init(client: TCPClient) {
        self.client = client
    }
    
    func startConnectionChecking(ipAddress: String, port: UInt16) {
        client.connectedCallback = {
            self.sendData()
        }
        
        client.preparedCallback = {
            print("Prepared for connection")
        }
        
        client.timeoutCallback = {
            print("Connection timeout")
        }
        
        client.checkingcomplete = {
            print("Checking complete")
        }
        
        client.allConnectionsCompleteCallback = {
            print("All connections complete")
        }
        
        client.startConnection(to: ipAddress, on: port) { success in
            if success {
                // Connection started successfully
                print("Connection started successfully")
            } else {
                // Connection failed
                print("Connection failed")
            }
        }
    }
    
    private func sendData() {
        client.sendData { success in
            if success {
                print("Data sent successfully")
               // self.receiveData()
            } else {
                print("Failed to send data")
            }
        }
    }
    
  
}

