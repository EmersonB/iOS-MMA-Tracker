import Foundation
import SwiftData

@Model
final class LoggedSession {
    var date: Date
    var typeRaw: String
    var disciplineRaw: String?
    var durationMin: Int
    var rpe: Int
    var soreness: Int
    var notes: String
    var healthKitWorkoutUUID: UUID?

    init(
        date: Date,
        type: SessionType,
        discipline: Discipline? = nil,
        durationMin: Int,
        rpe: Int,
        soreness: Int,
        notes: String = "",
        healthKitWorkoutUUID: UUID? = nil
    ) {
        self.date = date
        self.typeRaw = type.rawValue
        self.disciplineRaw = discipline?.rawValue
        self.durationMin = durationMin
        self.rpe = rpe
        self.soreness = soreness
        self.notes = notes
        self.healthKitWorkoutUUID = healthKitWorkoutUUID
    }

    var type: SessionType {
        get { SessionType(rawValue: typeRaw) ?? .rest }
        set { typeRaw = newValue.rawValue }
    }

    var discipline: Discipline? {
        get { disciplineRaw.flatMap(Discipline.init(rawValue:)) }
        set { disciplineRaw = newValue?.rawValue }
    }
}
