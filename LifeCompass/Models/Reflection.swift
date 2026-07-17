import Foundation
import SwiftData

@Model
final class Reflection {
    var id: UUID
    var weekStartDate: Date
    var wentWell: String
    var blockers: String
    var nextFocus: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        weekStartDate: Date,
        wentWell: String = "",
        blockers: String = "",
        nextFocus: String = "",
        createdAt: Date = .now
    ) {
        self.id = id
        self.weekStartDate = weekStartDate
        self.wentWell = wentWell
        self.blockers = blockers
        self.nextFocus = nextFocus
        self.createdAt = createdAt
    }
}
