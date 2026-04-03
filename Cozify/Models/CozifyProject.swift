import SwiftData
import Foundation

@Model
final class CozifyProject {
    var id: UUID
    var name: String
    var styleID: String?
    var budgetTotal: Double?
    var createdDate: Date
    var transformationIDs: [UUID]

    init(id: UUID = UUID(), name: String, styleID: String? = nil, budgetTotal: Double? = nil, createdDate: Date = Date(), transformationIDs: [UUID] = []) {
        self.id = id
        self.name = name
        self.styleID = styleID
        self.budgetTotal = budgetTotal
        self.createdDate = createdDate
        self.transformationIDs = transformationIDs
    }

    var style: CozyStyle? {
        guard let sid = styleID else { return nil }
        return CozyStyle.allStyles.first { $0.id == sid }
    }

    var roomCount: Int {
        transformationIDs.count
    }
}
