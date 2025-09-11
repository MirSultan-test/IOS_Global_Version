//
//  TCPIPCOnnectionManagerForPrint.swift
//  Runner
//
//  Created by Tht on 7/14/24.
//

import Foundation
import Network

protocol WorkcompleteDelegate: AnyObject {
    func chunkSendingDidComplete()
    func sendnextchunk()
    func getbufferdata()
    func onepagecomplete()
    func senddata(connection: NWConnection?)
    func chunkSendingDidFailWithError(_ error: Error)
    func connectionCallback(connection: NWConnection?)
    func didReceiveData(_ data: Data)
    func didReceiveSpecialData(_ data: Data)
    func FailedToConnected()
    func GetEndAtLastpage()
}

class TCPIPCOnnectionManagerForPrint {
    weak var delegate: WorkcompleteDelegate?
    static let shared = TCPIPCOnnectionManagerForPrint()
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
            self?.delegate?.FailedToConnected()
                }

        connection = NWConnection(host: host, port: port, using: .tcp)
        connection?.stateUpdateHandler = { [weak self] (newState) in
            switch newState {
            case .ready:
                print("Connected to \(host)")
                self?.delegate?.senddata(connection: self?.connection)
                timeoutWorkItem.cancel()
                
            case .failed(let error):
                print("Failed to connect: \(error)")
            case .preparing:
                print("Preparing")
            default:
                break
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: timeoutWorkItem)
        connection?.start(queue: .global())
    }

    func sendDataAndGetData() {
        let data: [UInt8] = [0x1B, 0x0B, 0x60, 0x0B]
        let dataObject = Data(data)
        connection?.send(content: dataObject, completion: .contentProcessed { [weak self] error in
            if let error = error {
                print("Send error: \(error)")
            } else {
                print("Data sent")
                
                    self?.delegate?.getbufferdata()
               
                
            }
        })
    }
    var chunkdataindex = 0

    func receiveDataWithTimeout(timeout: TimeInterval, completion: @escaping (Data?, Bool, Error?) -> Void) {
        let dispatchGroup = DispatchGroup()
        dispatchGroup.enter()

        var receivedData: Data?
        var isComplete: Bool = false
        var receiveError: Error?

        connection?.receive(minimumIncompleteLength: 1, maximumLength: 1024) { data, context, complete, error in
            if let data = data, !data.isEmpty {
                receivedData = data
            }
            isComplete = complete
            receiveError = error
            dispatchGroup.leave()
        }

        let result = dispatchGroup.wait(timeout: .now() + timeout)
        if result == .timedOut {
            completion(nil, false, nil)
        } else {
            completion(receivedData, isComplete, receiveError)
        }
    }

    func sendchunkdata(data: Data) {
        connection?.send(content: data, completion: .contentProcessed { [weak self] error in
            if let error = error {
                print("Send error: \(error)")
            } else {
                print("Data sent \(data)")
              
                    self?.delegate?.sendnextchunk()
                
                
            }
        })
        Thread.sleep(forTimeInterval: 0.02)
    }

    func completepagePrint() {
        delegate?.onepagecomplete()
        print("Ariflllllllll")
    }

    func cancelconnection() {
        connection?.cancel()
        connection = nil
    }

     func receiveDataContinuously() {
        guard let connection = connection else { return }
        shouldContinueReceiving = true

         
        func receiveNext() {
            connection.receive(minimumIncompleteLength: 1, maximumLength: 1024) { [weak self] data, context, isComplete, error in
                if let data = data, !data.isEmpty {
                    print("receivegetEnd \(data)")
                    if let receivedString = String(data: data, encoding: .utf8) {
                        print("Received string: \(receivedString)")
                        if receivedString.lowercased().contains("end")
                        {
                            self?.delegate?.GetEndAtLastpage()
                        }
                        else{
                            self?.delegate?.didReceiveData(data)
                        }
                    }
                   
                }
                if isComplete {
                    print("Connection closed")
                    self?.shouldContinueReceiving = false
                } else if let error = error {
                    print("Receive error: \(error)")
                    self?.shouldContinueReceiving = false
                } else if self?.shouldContinueReceiving == true {
                    receiveNext()
                }
            }
        }
         
        receiveNext()
        
    }
    func receivegetEnd() {
       guard let connection = connection else { return }
       shouldContinueReceiving = true

       func receiveNext() {
           connection.receive(minimumIncompleteLength: 1, maximumLength: 1024) { [weak self] data, context, isComplete, error in
               if let data = data, !data.isEmpty {
                   print("End \(data)")
                  
               }
               if isComplete {
                   print("Connection closed")
                   self?.shouldContinueReceiving = false
               } else if let error = error {
                   print("Receive error: \(error)")
                   self?.shouldContinueReceiving = false
               } else if self?.shouldContinueReceiving == true {
                   receiveNext()
               }
           }
       }

       receiveNext()
   }
    func receiveSpecialDataContinuously(enable:String!) {
        guard let connection = connection else { return }
        shouldContinueReceiving = true

        func receiveNext() {
            connection.receive(minimumIncompleteLength: 1, maximumLength: 1024) { [weak self] data, context, isComplete, error in
                if let data = data, !data.isEmpty {
                    print("JJJJJJ \(data)")
                   /*
                    if (self!.allpdfimages.count == 1)
                    {
                        self!.checkingcopythendismiss()
                    }
                    */
                    if enable.contains("1")
                    {}
                    self?.delegate?.didReceiveSpecialData(data)
                }
                if isComplete {
                    print("Connection closed")
                    self?.shouldContinueReceiving = false
                } else if let error = error {
                    print("Receive error: \(error)")
                    self?.shouldContinueReceiving = false
                } else if self?.shouldContinueReceiving == true {
                    receiveNext()
                }
            }
        }

        receiveNext()
    }
    //print
    
    //
}
