import Foundation
import SwiftData

@Model
final class PlannedSession {
    var dayOffset: Int
    var typeRaw: String
    var disciplineRaw: String?
    var durationMin: Int
    var intensity: Int
    var focus: String
    var plan: WeeklyPlan?

    init(
        dayOffset: Int,
        type: SessionType,
        discipline: Discipline? = nil,
        durationMin: Int,
        intensity: Int,
        focus: String,
        plan: WeeklyPlan? = nil
    ) {
        self.dayOffset = dayOffset
        self.typeRaw = type.rawValue
        self.disciplineRaw = discipline?.rawValue
        self.durationMin = durationMin
        self.intensity = intensity
        self.focus = focus
        self.plan = plan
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
