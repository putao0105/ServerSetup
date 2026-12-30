import Foundation

// Picker 用的選項
enum Difficulty: String, CaseIterable, Identifiable {
    case peaceful = "和平"
    case easy = "簡單"
    case normal = "普通"
    case hard = "困難"
    var id: Self { self }
}

enum GameMode: String, CaseIterable, Identifiable {
    case survival = "生存"
    case creative = "創造"
    case adventure = "冒險"
    case hardcore = "極限"
    var id: Self { self }

    var emoji: String {
        switch self {
        case .survival: return "⛏️"
        case .creative: return "🧱"
        case .adventure: return "🗺️"
        case .hardcore: return "💀"
        }
    }
}

let gameVersions = ["26.2", "26.1", "1.21.11", "1.20.4", "1.8.9"]
