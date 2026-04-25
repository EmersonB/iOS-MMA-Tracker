import Foundation
import SwiftData

@Model
final class Athlete {
    var name: String
    var disciplinesRaw: [String]
    var experienceYears: Int
    var weeklyTrainingHours: Double
    var primaryGoal: String
    var bodyweightKg: Double?
    var createdAt: Date

    init(
        name: String,
        disciplines: [Discipline],
        experienceYears: Int,
        weeklyTrainingHours: Double,
        primaryGoal: String,
        bodyweightKg: Double? = nil,
        createdAt: Date = .now
    ) {
        self.name = name
        self.disciplinesRaw = disciplines.map(\.rawValue)
        self.experienceYears = experienceYears
        self.weeklyTrainingHours = weeklyTrainingHours
        self.primaryGoal = primaryGoal
        self.bodyweightKg = bodyweightKg
        self.createdAt = createdAt
    }

    var disciplines: [Discipline] {
        get { disciplinesRaw.compactMap(Discipline.init(rawValue:)) }
        set { disciplinesRaw = newValue.map(\.rawValue) }
    }
}
