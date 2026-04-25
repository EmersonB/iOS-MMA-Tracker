import Foundation
import FoundationModels

@Generable
struct GenerableWeeklyPlan: Equatable {
    @Guide(description: "One short paragraph (2–3 sentences) explaining how this week balances skill, strength, mobility, and recovery for this athlete.")
    let rationale: String

    @Guide(description: "5 to 7 sessions covering Monday through Sunday. Include at least one rest day.")
    let sessions: [GenerableSession]
}

@Generable
struct GenerableSession: Equatable {
    @Guide(description: "0=Monday, 1=Tuesday, 2=Wednesday, 3=Thursday, 4=Friday, 5=Saturday, 6=Sunday.")
    let dayOffset: Int

    @Guide(description: "One of: skill, sparring, lifting, conditioning, mobility, rest.")
    let type: String

    @Guide(description: "Optional. One of: kickboxing, bjj, mma. Only set for skill or sparring sessions.")
    let discipline: String?

    @Guide(description: "Session duration in minutes, between 20 and 120. Use 0 for rest days.")
    let durationMin: Int

    @Guide(description: "Target rate of perceived exertion on a 1–10 scale. Use 1 for rest days.")
    let intensity: Int

    @Guide(description: "Short focus phrase, e.g. 'leg kicks + clinch', 'posterior chain', 'hip mobility'.")
    let focus: String
}
