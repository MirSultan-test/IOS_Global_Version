
import Foundation
import Network

class SimpleTCPClient {
    private var connection: NWConnection?
    var isConnected: Bool = false
    // 回调事件
    var onConnected: (() -> Void)?
    var onFailed: ((Error?) -> Void)?
    var onTimeout: (() -> Void)?
    var onDisconnected: (() -> Void)?
    
    /// 开始连接
    func connect(to ip: String, port: UInt16, timeout: TimeInterval = 5.0) {
        let host = NWEndpoint.Host(ip)
        guard let nwPort = NWEndpoint.Port(rawValue: port) else {
            print("Invalid port")
            return
        }
        
        connection = NWConnection(host: host, port: nwPort, using: .tcp)
        
        // 超时处理
        let timeoutTask = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            if self.connection?.state != .ready {
                self.connection?.cancel()
                self.onTimeout?()
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout, execute: timeoutTask)
        
        // 状态监听
        connection?.stateUpdateHandler = { [weak self] state in
            guard let self = self else { return }
            switch state {
            case .ready:
                timeoutTask.cancel()
                print("✅ Connected to \(ip):\(port)")
                self.isConnected = true
                self.onConnected?()
            case .failed(let error):
                timeoutTask.cancel()
               
                print("❌ Failed to connect: \(error)")
                self.isConnected = false
                self.onFailed?(error)
            case .waiting(let error):
                print("⚠️ Waiting: \(error)")
                self.isConnected = false
            case .cancelled:
                print("🔌 Connection cancelled")
                self.isConnected = false
                self.onDisconnected?()
            default:
                break
            }
        }
        
        connection?.start(queue: .global())
    }
    
    /// 发送数据
    func send(_ data: Data, completion: ((Error?) -> Void)? = nil) {
        connection?.send(content: data, completion: .contentProcessed({ error in
            if let error = error {
                print("❌ Send error: \(error)")
            } else {
                print("📤 Data sent: \(data)")
            }
            completion?(error)
        }))
    }
    
    /// 断开连接
    func disconnect() {
        connection?.cancel()
        isConnected = false
        connection = nil
    }
}
