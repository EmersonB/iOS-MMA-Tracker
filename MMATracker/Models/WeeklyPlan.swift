import Foundation
import SwiftData

@Model
final class WeeklyPlan {
    var weekStartDate: Date
    var generatedAt: Date
    var rationale: String

    @Relationship(deleteRule: .cascade, inverse: \PlannedSession.plan)
    var sessions: [PlannedSession]

    init(
        weekStartDate: Date,
        generatedAt: Date = .now,
        rationale: String,
        sessions: [PlannedSession] = []
    ) {
        self.weekStartDate = weekStartDate
        self.generatedAt = generatedAt
        self.rationale = rationale
        self.sessions = sessions
    }
}
