import Foundation
import CloudKit
import SwiftUI

// MARK: - Sync Status

enum SyncStatus: Equatable {
    case idle
    case syncing
    case synced
    case error(String)
}

// MARK: - CloudSyncService

@MainActor
final class CloudSyncService: ObservableObject {
    static let shared = CloudSyncService()

    private let container = CKContainer.default()
    private var database: CKDatabase { container.privateCloudDatabase }

    static let recordType = "TransformationRecord"

    @Published var syncStatus: SyncStatus = .idle

    private init() {}

    // MARK: - Gate

    private var canSync: Bool {
        AuthService.shared.isSignedIn
    }

    // MARK: - Upload

    func uploadTransformation(_ record: TransformationRecord) async {
        guard canSync else { return }
        syncStatus = .syncing

        do {
            let ckRecord: CKRecord
            if let existingID = record.syncID {
                ckRecord = CKRecord(recordType: Self.recordType, recordID: CKRecord.ID(recordName: existingID))
            } else {
                ckRecord = CKRecord(recordType: Self.recordType)
            }

            ckRecord["uuid"] = record.id.uuidString as CKRecordValue
            ckRecord["roomType"] = record.roomType as CKRecordValue
            ckRecord["date"] = record.date as CKRecordValue

            if let itemsJSON = record.itemsJSON {
                ckRecord["itemsJSON"] = itemsJSON as CKRecordValue
            }

            if let originalData = record.originalImageData {
                let tempOriginal = FileManager.default.temporaryDirectory.appendingPathComponent("\(record.id.uuidString)_original.jpg")
                try originalData.write(to: tempOriginal)
                ckRecord["originalImage"] = CKAsset(fileURL: tempOriginal)
            }

            if let transformedData = record.transformedImageData {
                let tempTransformed = FileManager.default.temporaryDirectory.appendingPathComponent("\(record.id.uuidString)_transformed.jpg")
                try transformedData.write(to: tempTransformed)
                ckRecord["transformedImage"] = CKAsset(fileURL: tempTransformed)
            }

            let savedRecord = try await database.save(ckRecord)
            record.syncID = savedRecord.recordID.recordName
            syncStatus = .synced
        } catch {
            syncStatus = .error(error.localizedDescription)
        }
    }

    // MARK: - Fetch

    func fetchRemoteTransformations() async -> [TransformationRecord] {
        guard canSync else { return [] }
        syncStatus = .syncing

        do {
            let query = CKQuery(
                recordType: Self.recordType,
                predicate: NSPredicate(value: true)
            )
            query.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]

            let (results, _) = try await database.records(matching: query)

            var transformations: [TransformationRecord] = []
            for (_, result) in results {
                guard let ckRecord = try? result.get() else { continue }
                guard let uuidString = ckRecord["uuid"] as? String,
                      let uuid = UUID(uuidString: uuidString),
                      let roomType = ckRecord["roomType"] as? String,
                      let date = ckRecord["date"] as? Date else { continue }

                let originalData = (ckRecord["originalImage"] as? CKAsset)
                    .flatMap { $0.fileURL }
                    .flatMap { try? Data(contentsOf: $0) }

                let transformedData = (ckRecord["transformedImage"] as? CKAsset)
                    .flatMap { $0.fileURL }
                    .flatMap { try? Data(contentsOf: $0) }

                let itemsJSON = ckRecord["itemsJSON"] as? Data

                let record = TransformationRecord(
                    id: uuid,
                    roomType: roomType,
                    date: date,
                    originalImageData: originalData,
                    transformedImageData: transformedData,
                    syncID: ckRecord.recordID.recordName
                )
                record.itemsJSON = itemsJSON
                transformations.append(record)
            }

            syncStatus = .synced
            return transformations
        } catch {
            syncStatus = .error(error.localizedDescription)
            return []
        }
    }

    // MARK: - Sync All (latest-write-wins)

    func syncAll(localRecords: [TransformationRecord], save: (TransformationRecord) -> Void) async {
        guard canSync else { return }
        syncStatus = .syncing

        let remoteRecords = await fetchRemoteTransformations()
        let remoteByUUID = Dictionary(
            remoteRecords.map { ($0.id, $0) },
            uniquingKeysWith: { a, b in a.date > b.date ? a : b }
        )

        for local in localRecords {
            if let remote = remoteByUUID[local.id] {
                if local.date >= remote.date {
                    await uploadTransformation(local)
                } else {
                    local.roomType = remote.roomType
                    local.originalImageData = remote.originalImageData
                    local.transformedImageData = remote.transformedImageData
                    local.itemsJSON = remote.itemsJSON
                    local.syncID = remote.syncID
                    local.date = remote.date
                    save(local)
                }
            } else {
                await uploadTransformation(local)
            }
        }

        let localIDs = Set(localRecords.map(\.id))
        for remote in remoteRecords where !localIDs.contains(remote.id) {
            save(remote)
        }

        syncStatus = .synced
    }
}
