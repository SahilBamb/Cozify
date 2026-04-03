import XCTest
@testable import Cozify

final class ModelTests: XCTestCase {
    
    func testCozyItemEncoding() throws {
        let item = CozyItem(
            name: "Test Blanket",
            category: .textiles,
            description: "A cozy blanket",
            estimatedPrice: "$30 - $50",
            amazonSearchURL: "https://www.amazon.com/s?k=test+blanket"
        )
        let data = try JSONEncoder().encode(item)
        let decoded = try JSONDecoder().decode(CozyItem.self, from: data)
        XCTAssertEqual(decoded.name, item.name)
        XCTAssertEqual(decoded.category, item.category)
        XCTAssertEqual(decoded.estimatedPrice, item.estimatedPrice)
        XCTAssertEqual(decoded.amazonSearchURL, item.amazonSearchURL)
    }
    
    func testCozyItemAmazonURL() {
        let item = CozyItem(
            name: "Lamp",
            category: .lighting,
            description: "A warm lamp",
            estimatedPrice: "$20",
            amazonSearchURL: "https://www.amazon.com/s?k=warm+lamp"
        )
        XCTAssertNotNil(item.amazonURL)
        XCTAssertEqual(item.amazonURL?.host, "www.amazon.com")
    }
    
    func testItemCategoryMapping() {
        for category in ItemCategory.allCases {
            XCTAssertFalse(category.icon.isEmpty, "\(category.rawValue) should have an icon")
            XCTAssertFalse(category.rawValue.isEmpty, "\(category) should have a raw value")
        }
    }
    
    func testAllCategoriesHaveUniqueIcons() {
        let icons = ItemCategory.allCases.map(\.icon)
        let unique = Set(icons)
        XCTAssertEqual(icons.count, unique.count, "Each category should have a unique icon")
    }
}
