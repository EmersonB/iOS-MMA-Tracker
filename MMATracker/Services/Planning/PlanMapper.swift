import Foundation
import SwiftData

enum PlanMapper {
    static func mondayOfCurrentWeek(now: Date = .now, calendar: Calendar = .current) -> Date {
        var cal = calendar
        cal.firstWeekday = 2 // Monday
        let comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)
        return cal.date(from: comps) ?? now
    }

    static func makePlan(
        from generated: GenerableWeeklyPlan,
        weekStart: Date = mondayOfCurrentWeek()
    ) -> WeeklyPlan {
        let plan = WeeklyPlan(
            weekStartDate: weekStart,
            generatedAt: .now,
            rationale: generated.rationale
        )
        plan.sessions = generated.sessions.map { session in
            PlannedSession(
                dayOffset: clamp(session.dayOffset, min: 0, max: 6),
                type: SessionType(rawValue: session.type.lowercased()) ?? .skill,
                discipline: session.discipline.flatMap { Discipline(rawValue: $0.lowercased()) },
                durationMin: max(0, session.durationMin),
                intensity: clamp(session.intensity, min: 1, max: 10),
                focus: session.focus,
                plan: plan
            )
        }
        return plan
    }

    private static func clamp(_ value: Int, min lower: Int, max upper: Int) -> Int {
        Swift.max(lower, Swift.min(upper, value))
    }
}
