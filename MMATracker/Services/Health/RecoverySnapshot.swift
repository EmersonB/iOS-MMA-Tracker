import Foundation

struct RecoverySnapshot: Sendable, Equatable {
    var avgHRVms: Double?
    var avgRestingHR: Double?
    var avgSleepHours: Double?
    var totalWorkoutMinutesLast7Days: Int
    var capturedAt: Date

    static let empty = RecoverySnapshot(
        avgHRVms: nil,
        avgRestingHR: nil,
        avgSleepHours: nil,
        totalWorkoutMinutesLast7Days: 0,
        capturedAt: .now
    )

    var humanSummary: String {
        var parts: [String] = []
        if let hrv = avgHRVms {
            parts.append("HRV \(Int(hrv)) ms")
        }
        if let rhr = avgRestingHR {
            parts.append("Resting HR \(Int(rhr)) bpm")
        }
        if let sleep = avgSleepHours {
            parts.append(String(format: "Sleep %.1f h", sleep))
        }
        parts.append("\(totalWorkoutMinutesLast7Days) min trained / 7d")
        return parts.joined(separator: " · ")
    }
}
