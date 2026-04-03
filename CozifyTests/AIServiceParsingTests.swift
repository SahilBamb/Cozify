import XCTest
@testable import Cozify

final class AIServiceParsingTests: XCTestCase {
    
    func testVisionAnalysisDecoding() throws {
        let json = """
        {
            "roomType": "Living Room",
            "transformationDescription": "Add warm blankets and soft lighting.",
            "items": [
                {
                    "name": "Chunky Knit Blanket",
                    "category": "Textiles",
                    "description": "A warm throw for the sofa",
                    "estimatedPrice": "$40 - $60",
                    "searchQuery": "chunky knit throw blanket cream"
                },
                {
                    "name": "Himalayan Salt Lamp",
                    "category": "Lighting",
                    "description": "Warm amber glow",
                    "estimatedPrice": "$25 - $35",
                    "searchQuery": "himalayan salt lamp"
                }
            ]
        }
        """.data(using: .utf8)!
        
        let analysis = try JSONDecoder().decode(VisionAnalysis.self, from: json)
        XCTAssertEqual(analysis.roomType, "Living Room")
        XCTAssertEqual(analysis.items.count, 2)
        XCTAssertEqual(analysis.items[0].name, "Chunky Knit Blanket")
        XCTAssertEqual(analysis.items[1].category, "Lighting")
    }
    
    func testVisionItemToCozyItemMapping() {
        let visionItem = VisionItem(
            name: "Test Candle",
            category: "Candles",
            description: "A warm candle",
            estimatedPrice: "$15",
            searchQuery: "vanilla soy candle"
        )
        
        let category = ItemCategory(rawValue: visionItem.category) ?? .decor
        XCTAssertEqual(category, .candles)
        
        let searchTerms = visionItem.searchQuery
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? visionItem.name
        let amazonURL = "https://www.amazon.com/s?k=\(searchTerms)"
        XCTAssertTrue(amazonURL.contains("vanilla"))
    }
    
    func testUnknownCategoryFallsBackToDecor() {
        let category = ItemCategory(rawValue: "UnknownCategory")
        XCTAssertNil(category)
        let fallback = category ?? .decor
        XCTAssertEqual(fallback, .decor)
    }
    
    func testChatCompletionResponseDecoding() throws {
        let json = """
        {
            "choices": [
                {
                    "message": {
                        "content": "Hello world"
                    }
                }
            ]
        }
        """.data(using: .utf8)!
        
        let response = try JSONDecoder().decode(ChatCompletionResponse.self, from: json)
        XCTAssertEqual(response.choices.count, 1)
        XCTAssertEqual(response.choices[0].message.content, "Hello world")
    }
    
    func testImageEditResponseDecoding() throws {
        let json = """
        {
            "data": [
                {
                    "b64_json": "dGVzdA==",
                    "url": null
                }
            ]
        }
        """.data(using: .utf8)!
        
        let response = try JSONDecoder().decode(ImageEditResponse.self, from: json)
        XCTAssertEqual(response.data?.count, 1)
        XCTAssertEqual(response.data?[0].b64_json, "dGVzdA==")
    }
}
