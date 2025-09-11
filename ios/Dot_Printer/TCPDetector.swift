//
//  TCPDetector.swift
//  Runner
//
//  Created by Tht on 9/7/24.
//

import Foundation
import Network

protocol DetectorDelegate: AnyObject {
    func connectedToTheTCP()
    func TimeoutAnfFailedToConnect()
}

class TCPDetector {
    weak var delegate: DetectorDelegate?
    static let shared = TCPDetector()
    private var connection: NWConnection?
    private var shouldContinueReceiving = true
    private var allpdfimages: [Data] = []
    private  var currentIndex = 0
    private init() {}
    func startTCPConnection(ipaddress: String){
        //setup
        let host = NWEndpoint.Host(ipaddress)
        let port = NWEndpoint.Port(integerLiteral: 9100)
        let timeoutWorkItem = DispatchWorkItem { [weak self] in
                    print("Connection timeout")
                    self?.connection?.cancel()
            self?.delegate?.TimeoutAnfFailedToConnect()
                }

        connection = NWConnection(host: host, port: port, using: .tcp)
        connection?.stateUpdateHandler = { [weak self] (newState) in
            switch newState {
            case .ready:
                print("Connected to \(host)")
                self?.connection?.cancel()
                self?.delegate?.connectedToTheTCP()
                timeoutWorkItem.cancel()
                
            case .failed(let error):
                print("Failed to connect: \(error)")
            case .preparing:
                print("Preparing")
            default:
                break
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: timeoutWorkItem)
        connection?.start(queue: .global())
    }
}
