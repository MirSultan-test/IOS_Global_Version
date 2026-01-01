//
//  CheckConnectedIP.swift
//  Runner
//
//  Created by Tht on 6/30/24.
//

import Foundation
//
//  Tcp:IpConnection.swift
//  ConnectIPagain
//
//  Created by sang on 29/6/24.
//

import Foundation
import Foundation
import Network

class TCPConnectionManager22 {
    private var connection: NWConnection?
    private let host: NWEndpoint.Host
    private let port: NWEndpoint.Port

    init(host: String, port: UInt16) {
        self.host = NWEndpoint.Host(host)
        self.port = NWEndpoint.Port(integerLiteral: port)
    }

    func connect(timeout: TimeInterval, completion: @escaping (Result<Void, Error>) -> Void) {
        let parameters = NWParameters.tcp
        let endpoint = NWEndpoint.hostPort(host: host, port: port)
        connection = NWConnection(to: endpoint, using: parameters)

        guard let connection = connection else {
            completion(.failure(NSError(domain: "TCPConnectionManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create connection"])))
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
                completion(.failure(NSError(domain: "TCPConnectionManager", code: -2, userInfo: [NSLocalizedDescriptionKey: "Connection timed out"])))
            }
        }
    }

    func send(data: Data, completion: @escaping (NWError?) -> Void) {
        connection?.send(content: data, completion: .contentProcessed(completion))
    }

    func receive(completion: @escaping (Data?, NWError?) -> Void) {
        connection?.receive(minimumIncompleteLength: 1, maximumLength: 1024) { data, context, isComplete, error in
            completion(data, error)
        }
    }

    func disconnect() {
        connection?.cancel()
        connection = nil
    }
}

// Example usage
