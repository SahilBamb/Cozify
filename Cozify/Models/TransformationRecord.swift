import SwiftData
import SwiftUI

@Model
final class TransformationRecord {
    var id: UUID
    var roomType: String
    var date: Date
    @Attribute(.externalStorage) var originalImageData: Data?
    @Attribute(.externalStorage) var transformedImageData: Data?
    var itemsJSON: Data?
    var syncID: String?

    init(id: UUID = UUID(), roomType: String, date: Date = Date(), originalImageData: Data? = nil, transformedImageData: Data? = nil, items: [CozyItem] = [], syncID: String? = nil) {
        self.id = id
        self.roomType = roomType
        self.date = date
        self.originalImageData = originalImageData
        self.transformedImageData = transformedImageData
        self.itemsJSON = try? JSONEncoder().encode(items)
        self.syncID = syncID
    }

    var originalImage: UIImage? {
        guard let data = originalImageData else { return nil }
        return UIImage(data: data)
    }

    var transformedImage: UIImage? {
        guard let data = transformedImageData else { return nil }
        return UIImage(data: data)
    }

    var items: [CozyItem] {
        guard let data = itemsJSON else { return [] }
        return (try? JSONDecoder().decode([CozyItem].self, from: data)) ?? []
    }

    func toResult() -> TransformationResult? {
        guard let original = originalImage else { return nil }
        return TransformationResult(
            id: id,
            originalImage: original,
            transformedImage: transformedImage,
            items: items,
            date: date,
            roomType: roomType
        )
    }

    static func from(_ result: TransformationResult) -> TransformationRecord {
        TransformationRecord(
            id: result.id,
            roomType: result.roomType,
            date: result.date,
            originalImageData: result.originalImage.jpegData(compressionQuality: 0.8),
            transformedImageData: result.transformedImage?.jpegData(compressionQuality: 0.8),
            items: result.items
        )
    }
}
