import Foundation
import Network
import Observation

/// Tracks device reachability using `NWPathMonitor`. All published state is updated on the main actor.
@Observable
final class NetworkMonitor {
    enum ConnectionType: String, Sendable {
        case wifi
        case cellular
        case wiredEthernet
        case other
        case unknown
    }

    static let shared = NetworkMonitor()

    private(set) var isConnected: Bool = false
    private(set) var connectionType: ConnectionType = .unknown

    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "com.cozify.networkmonitor")

    private init() {
        let m = NWPathMonitor()
        self.monitor = m

        m.pathUpdateHandler = { [weak self] path in
            Task { @MainActor [weak self] in
                self?.update(from: path)
            }
        }

        m.start(queue: queue)

        Task { @MainActor [weak self] in
            self?.update(from: m.currentPath)
        }
    }

    deinit {
        monitor.cancel()
    }

    @MainActor
    private func update(from path: NWPath) {
        isConnected = path.status == .satisfied
        connectionType = Self.connectionType(for: path)
    }

    private static func connectionType(for path: NWPath) -> ConnectionType {
        if path.usesInterfaceType(.wifi) { return .wifi }
        if path.usesInterfaceType(.cellular) { return .cellular }
        if path.usesInterfaceType(.wiredEthernet) { return .wiredEthernet }
        if path.usesInterfaceType(.other) { return .other }
        return .unknown
    }
}
