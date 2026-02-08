import Foundation
import SwiftUI

// MARK: - Decision Category

enum DecisionCategory: String, CaseIterable, Codable {
    case career = "Career"
    case financial = "Financial"
    case relationships = "Relationships"
    case health = "Health"
    case business = "Business"
    case personal = "Personal"
    case other = "Other"

    var color: Color {
        switch self {
        case .career: return Color(hex: "3B82F6")       // Blue
        case .financial: return Color(hex: "10B981")     // Green
        case .relationships: return Color(hex: "F472B6") // Pink
        case .health: return Color(hex: "EF4444")        // Red
        case .business: return Color(hex: "8B5CF6")      // Purple
        case .personal: return Color(hex: "F59E0B")      // Amber
        case .other: return Color(hex: "6B7280")         // Gray
        }
    }

    var icon: String {
        switch self {
        case .career: return "briefcase.fill"
        case .financial: return "dollarsign.circle.fill"
        case .relationships: return "heart.fill"
        case .health: return "heart.text.square.fill"
        case .business: return "building.2.fill"
        case .personal: return "person.fill"
        case .other: return "square.grid.2x2.fill"
        }
    }
}

// MARK: - Decision Status

enum DecisionStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case reviewed = "Reviewed"
    case archived = "Archived"

    var color: Color {
        switch self {
        case .pending: return .blue
        case .reviewed: return .green
        case .archived: return .gray
        }
    }
}

// MARK: - Emotional State (Phase 2, but included for data model completeness)

enum EmotionalState: String, CaseIterable, Codable {
    case calm = "Calm"
    case stressed = "Stressed"
    case excited = "Excited"
    case anxious = "Anxious"
    case tired = "Tired"
    case confident = "Confident"
    case uncertain = "Uncertain"
}
