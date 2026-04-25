import Foundation
import SwiftUI

enum SessionType: String, Codable, CaseIterable, Identifiable, Hashable {
    case skill
    case sparring
    case lifting
    case conditioning
    case mobility
    case rest

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .skill: "Skill"
        case .sparring: "Sparring"
        case .lifting: "Lifting"
        case .conditioning: "Conditioning"
        case .mobility: "Mobility"
        case .rest: "Rest"
        }
    }

    var symbolName: String {
        switch self {
        case .skill: "figure.martial.arts"
        case .sparring: "figure.boxing"
        case .lifting: "dumbbell.fill"
        case .conditioning: "figure.run"
        case .mobility: "figure.flexibility"
        case .rest: "bed.double.fill"
        }
    }

    var tint: Color {
        switch self {
        case .skill: .orange
        case .sparring: .red
        case .lifting: .blue
        case .conditioning: .purple
        case .mobility: .green
        case .rest: .gray
        }
    }
}
