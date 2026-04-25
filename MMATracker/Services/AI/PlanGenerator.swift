import Foundation
import FoundationModels

enum PlanGeneratorError: LocalizedError {
    case modelUnavailable(String)
    case generationFailed(String)

    var errorDescription: String? {
        switch self {
        case .modelUnavailable(let reason): "Apple Intelligence unavailable: \(reason)"
        case .generationFailed(let reason): "Plan generation failed: \(reason)"
        }
    }
}

struct PlanGenerator {
    func availability() -> SystemLanguageModel.Availability {
        SystemLanguageModel.default.availability
    }

    func generate(
        for athlete: Athlete,
        recovery: RecoverySnapshot
    ) async throws -> GenerableWeeklyPlan {
        switch availability() {
        case .available:
            break
        case .unavailable(let reason):
            throw PlanGeneratorError.modelUnavailable(String(describing: reason))
        }

        let session = LanguageModelSession(instructions: Self.systemInstructions)
        let prompt = Self.buildPrompt(athlete: athlete, recovery: recovery)

        do {
            let response = try await session.respond(
                to: prompt,
                generating: GenerableWeeklyPlan.self
            )
            return response.content
        } catch {
            throw PlanGeneratorError.generationFailed(error.localizedDescription)
        }
    }

    static let systemInstructions = """
    You are a strength & conditioning coach for combat athletes (kickboxing, BJJ, MMA).
    Build weekly plans that balance four pillars:
      1. Skill — striking, grappling, drilling, and live sparring.
      2. Strength — barbell-based lifting focused on the posterior chain, presses, and rotational power.
      3. Conditioning — anaerobic/aerobic work matched to the athlete's fight-style demands.
      4. Recovery — mobility sessions and at least one full rest day.
    Respect the athlete's weekly time budget; do not exceed it. If recovery markers are poor
    (low HRV, short sleep, high resting HR), reduce intensity and add mobility/rest. If markers
    are strong, you may push intensity. Never schedule hard sparring back-to-back with heavy
    lower-body lifting. Return concrete, specific sessions.
    """

    static func buildPrompt(athlete: Athlete, recovery: RecoverySnapshot) -> String {
        let disciplines = athlete.disciplines.map(\.displayName).joined(separator: ", ")
        var lines: [String] = [
            "Generate a 7-day training plan for the following athlete.",
            "",
            "Athlete:",
            "- Name: \(athlete.name)",
            "- Disciplines: \(disciplines.isEmpty ? "MMA" : disciplines)",
            "- Experience: \(athlete.experienceYears) years",
            "- Weekly time budget: \(String(format: "%.1f", athlete.weeklyTrainingHours)) hours",
            "- Primary goal: \(athlete.primaryGoal)"
        ]
        if let bw = athlete.bodyweightKg {
            lines.append("- Bodyweight: \(String(format: "%.1f", bw)) kg")
        }

        lines.append("")
        lines.append("Recent recovery (last 7 days):")
        if let hrv = recovery.avgHRVms {
            lines.append("- Avg HRV (SDNN): \(Int(hrv)) ms")
        } else {
            lines.append("- Avg HRV: not available")
        }
        if let rhr = recovery.avgRestingHR {
            lines.append("- Avg resting HR: \(Int(rhr)) bpm")
        } else {
            lines.append("- Avg resting HR: not available")
        }
        if let sleep = recovery.avgSleepHours {
            lines.append("- Avg sleep: \(String(format: "%.1f", sleep)) h")
        } else {
            lines.append("- Avg sleep: not available")
        }
        lines.append("- Total training in last 7 days: \(recovery.totalWorkoutMinutesLast7Days) minutes")

        lines.append("")
        lines.append("Return 5 to 7 sessions across days 0 (Monday) through 6 (Sunday), including at least one rest day, and a short rationale.")
        return lines.joined(separator: "\n")
    }
}
