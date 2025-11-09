import Foundation
import Network

class NetworkMonitor {
    static let shared = NetworkMonitor()  // Singleton instance

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue.global(qos: .background)

    var isConnected: Bool = false
    var connectionType: ConnectionType = .unknown

    var onConnected: (() -> Void)?
    var onDisconnected: (() -> Void)?

    enum ConnectionType {
        case wifi
        case cellular
        case ethernet
        case unknown
    }

    private init() {}  // Private initializer to prevent external instantiation

    // Start monitoring network changes
    func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            
            let wasConnected = self.isConnected
            self.isConnected = path.status == .satisfied
            
            if path.usesInterfaceType(.wifi) {
                self.connectionType = .wifi
            } else if path.usesInterfaceType(.cellular) {
                self.connectionType = .cellular
            } else if path.usesInterfaceType(.wiredEthernet) {
                self.connectionType = .ethernet
            } else {
                self.connectionType = .unknown
            }
            
            // Trigger callback on connection status change
            if self.isConnected && !wasConnected {
                DispatchQueue.main.async {
                    self.onConnected?()
                }
            } else if !self.isConnected && wasConnected {
                DispatchQueue.main.async {
                    self.onDisconnected?()
                }
            }
        }
        
        monitor.start(queue: queue)
    }

    // Stop monitoring network changes
    func stopMonitoring() {
        monitor.cancel()
    }
}
