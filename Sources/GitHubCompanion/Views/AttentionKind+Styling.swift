import SwiftUI

extension AttentionKind {
    var accentColor: Color {
        switch self {
        case .reviewRequested:
            Color(red: 0.34, green: 0.72, blue: 0.98)
        case .mention:
            Color(red: 0.98, green: 0.78, blue: 0.35)
        case .failingChecks:
            Color(red: 0.97, green: 0.39, blue: 0.33)
        case .stale:
            Color(red: 0.63, green: 0.64, blue: 0.74)
        case .other:
            Color(red: 0.42, green: 0.78, blue: 0.68)
        }
    }

    var iconName: String {
        switch self {
        case .reviewRequested:
            "checkmark.seal.fill"
        case .mention:
            "at"
        case .failingChecks:
            "exclamationmark.triangle.fill"
        case .stale:
            "clock.arrow.circlepath"
        case .other:
            "bell.fill"
        }
    }
}
