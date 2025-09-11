
import Foundation

class SocketConnection: NSObject, StreamDelegate {
    private var inputStream: InputStream!
    private var outputStream: OutputStream!
     var isConnected = false
    var  checkkk =  false
    private let host: CFString = "192.168.244.161" as CFString
    private let port: UInt32 = 9100
    private var readStream: Unmanaged<CFReadStream>?
    private var writeStream: Unmanaged<CFWriteStream>?
    var connectionStatusUpdate: ((Bool) -> Void)?
    private var connectionTimeout: TimeInterval = 0.1
    var checking = "1"
    func setupNetworkCommunication(ipaddress : String!,checking : String!) {
        self.checking = checking!
        CFStreamCreatePairWithSocketToHost(kCFAllocatorDefault, ipaddress! as CFString, port, &readStream, &writeStream)
        inputStream = readStream!.takeRetainedValue()
        outputStream = writeStream!.takeRetainedValue()
        inputStream.delegate = self
        outputStream.delegate = self
        inputStream.schedule(in: .current, forMode: .common)
        outputStream.schedule(in: .current, forMode: .common)
        inputStream.open()
        outputStream.open()
        DispatchQueue.main.asyncAfter(deadline: .now() + connectionTimeout) { [weak self] in
            self?.checkConnectionStatus()
        }
    }

    func stream(_ aStream: Stream, handle eventCode: Stream.Event) {
        switch eventCode {
        case .openCompleted:
            if aStream == inputStream || aStream == outputStream && !isConnected {
                isConnected = true
                connectionStatusUpdate?(true)
                    inputStream.close()
                    outputStream.close()
                    inputStream.remove(from: .current, forMode: .common)
                    outputStream.remove(from: .current, forMode: .common)
                    print("JJJJJJJJ")
                print("Stream opened")
            }
        case .hasBytesAvailable:
            readAvailableBytes(stream: aStream as! InputStream)
        case .endEncountered, .errorOccurred:
            print("Stream error: \(aStream.streamError?.localizedDescription ?? "unknown error")")
            closeConnection()
        default:
            break
        }
    }

    private func readAvailableBytes(stream: InputStream) {
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 4096)
        while stream.hasBytesAvailable {
            let numberOfBytesRead = inputStream.read(buffer, maxLength: 4096)
            if numberOfBytesRead < 0 {
                if let error = stream.streamError {
                    print("Error reading bytes: \(error.localizedDescription)")
                }
                break
            }
            if let output = String(bytesNoCopy: buffer, length: numberOfBytesRead, encoding: .utf8, freeWhenDone: true) {
                print("Received: \(output)")
            }
        }
        buffer.deallocate()
    }

    func send(message: String) {
        guard let data = message.data(using: .utf8) else { return }
        data.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
            if let baseAddress = bytes.baseAddress, bytes.count > 0 {
                outputStream.write(baseAddress.assumingMemoryBound(to: UInt8.self), maxLength: bytes.count)
            }
        }
    }

    func closeConnection() {
        inputStream.close()
        outputStream.close()
        inputStream.remove(from: .current, forMode: .common)
        outputStream.remove(from: .current, forMode: .common)
    }
    func getStreams() -> (InputStream?, OutputStream?) {
            return (inputStream, outputStream)
        }
    private func checkConnectionStatus() {
        if !isConnected {
            closeConnection()
            connectionStatusUpdate?(false)
            checkkk = true
            print("Connection timed out")
        }
    }

    func isConnected22() -> Bool {
        return isConnected
    }
}

