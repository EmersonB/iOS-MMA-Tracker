import Foundation

enum Discipline: String, Codable, CaseIterable, Identifiable, Hashable {
    case kickboxing
    case bjj
    case mma

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .kickboxing: "Kickboxing"
        case .bjj: "BJJ"
        case .mma: "MMA"
        }
    }

    var symbolName: String {
        switch self {
        case .kickboxing: "figure.kickboxing"
        case .bjj: "figure.martial.arts"
        case .mma: "figure.boxing"
        }
    }
}
