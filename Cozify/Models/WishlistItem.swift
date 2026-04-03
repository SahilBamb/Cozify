import SwiftData
import SwiftUI

@Model
final class WishlistItem {
    var id: UUID
    var name: String
    var categoryRaw: String
    var itemDescription: String
    var estimatedPrice: String
    var amazonSearchURL: String
    var dateAdded: Date
    var roomType: String

    var category: ItemCategory {
        ItemCategory(rawValue: categoryRaw) ?? .decor
    }

    var amazonURL: URL? {
        URL(string: amazonSearchURL)
    }

    var priceMidpoint: Double {
        let cleaned = estimatedPrice
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)

        if cleaned.contains("-") || cleaned.contains("–") {
            let separator: Character = cleaned.contains("–") ? "–" : "-"
            let parts = cleaned.split(separator: separator)
                .compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
            if parts.count == 2 {
                return (parts[0] + parts[1]) / 2.0
            }
        }

        if let value = Double(cleaned) {
            return value
        }

        return 0
    }

    init(id: UUID = UUID(), name: String, categoryRaw: String, itemDescription: String, estimatedPrice: String, amazonSearchURL: String, dateAdded: Date = Date(), roomType: String) {
        self.id = id
        self.name = name
        self.categoryRaw = categoryRaw
        self.itemDescription = itemDescription
        self.estimatedPrice = estimatedPrice
        self.amazonSearchURL = amazonSearchURL
        self.dateAdded = dateAdded
        self.roomType = roomType
    }

    static func from(_ item: CozyItem, roomType: String) -> WishlistItem {
        WishlistItem(
            name: item.name,
            categoryRaw: item.category.rawValue,
            itemDescription: item.description,
            estimatedPrice: item.estimatedPrice,
            amazonSearchURL: item.amazonSearchURL,
            roomType: roomType
        )
    }
}
