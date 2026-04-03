import Foundation
import Combine
import ARKit

#if canImport(RoomPlan)
import RoomPlan
#endif

struct RoomDimensions: Equatable {
    var width: Float = 0
    var length: Float = 0
    var height: Float = 0

    var summary: String {
        let w = String(format: "%.1f", width)
        let l = String(format: "%.1f", length)
        let h = String(format: "%.1f", height)
        return "\(w)m × \(l)m × \(h)m"
    }

    var promptSnippet: String {
        "Room dimensions: approximately \(String(format: "%.1f", width))m wide × \(String(format: "%.1f", length))m long × \(String(format: "%.1f", height))m high."
    }
}

@MainActor
class RoomScanner: NSObject, ObservableObject {
    @Published var dimensions = RoomDimensions()
    @Published var isScanning = false
    @Published var scanCompleted = false
    @Published var errorMessage: String?

    static var isLiDARAvailable: Bool {
        #if canImport(RoomPlan)
        if #available(iOS 16.0, *) {
            return ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh)
        }
        #endif
        return false
    }

    #if canImport(RoomPlan)
    @available(iOS 16.0, *)
    private var captureSession: RoomCaptureSession?

    @available(iOS 16.0, *)
    private var sessionConfig: RoomCaptureSession.Configuration {
        RoomCaptureSession.Configuration()
    }
    #endif

    func startScanning() {
        #if canImport(RoomPlan)
        if #available(iOS 16.0, *) {
            errorMessage = nil
            scanCompleted = false
            dimensions = RoomDimensions()

            let session = RoomCaptureSession()
            session.delegate = self
            captureSession = session
            session.run(configuration: sessionConfig)
            isScanning = true
        }
        #endif
    }

    func stopScanning() {
        #if canImport(RoomPlan)
        if #available(iOS 16.0, *) {
            captureSession?.stop()
            isScanning = false
        }
        #endif
    }
}

// MARK: - RoomCaptureSessionDelegate

#if canImport(RoomPlan)
@available(iOS 16.0, *)
extension RoomScanner: RoomCaptureSessionDelegate {
    nonisolated func captureSession(_ session: RoomCaptureSession, didUpdate room: CapturedRoom) {
        let walls = room.walls
        guard !walls.isEmpty else { return }

        var minX: Float = .greatestFiniteMagnitude
        var maxX: Float = -.greatestFiniteMagnitude
        var minZ: Float = .greatestFiniteMagnitude
        var maxZ: Float = -.greatestFiniteMagnitude
        var maxHeight: Float = 0

        for wall in walls {
            let pos = wall.transform.columns.3
            let halfWidth = wall.dimensions.x / 2
            let halfHeight = wall.dimensions.y / 2

            minX = min(minX, pos.x - halfWidth)
            maxX = max(maxX, pos.x + halfWidth)
            minZ = min(minZ, pos.z - halfWidth)
            maxZ = max(maxZ, pos.z + halfWidth)
            maxHeight = max(maxHeight, wall.dimensions.y)
            _ = halfHeight
        }

        let dims = RoomDimensions(
            width: maxX - minX,
            length: maxZ - minZ,
            height: maxHeight
        )

        Task { @MainActor in
            self.dimensions = dims
        }
    }

    nonisolated func captureSession(_ session: RoomCaptureSession, didEndWith data: CapturedRoomData, error: (any Error)?) {
        Task { @MainActor in
            self.isScanning = false
            if let error = error {
                self.errorMessage = error.localizedDescription
            } else {
                self.scanCompleted = true
            }
        }
    }
}
#endif
