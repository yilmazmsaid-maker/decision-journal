import SwiftUI

enum AppConstants {
    static let appName = "Decision Journal"

    // MARK: - Colors
    enum Colors {
        static let primary = Color(hex: "1E3A8A")
        static let success = Color(hex: "059669")
        static let warning = Color(hex: "D97706")
        static let danger = Color(hex: "DC2626")
    }

    // MARK: - Validation Limits
    enum Limits {
        static let titleMaxLength = 100
        static let contextMaxLength = 1000
        static let reasoningMaxLength = 2000
        static let expectedOutcomeMaxLength = 500
        static let outcomeMaxLength = 1000
        static let lessonsMaxLength = 1000
        static let confidenceMin = 1
        static let confidenceMax = 10
        static let confidenceDefault = 5
        static let satisfactionMin = 1
        static let satisfactionMax = 10
    }

    // MARK: - Review Date Presets (in days)
    enum ReviewPresets {
        static let thirtyDays = 30
        static let ninetyDays = 90
        static let sixMonths = 180
        static let oneYear = 365
    }

    // MARK: - Notifications
    enum Notifications {
        static let defaultReminderHour = 9
        static let defaultReminderMinute = 0
        static let defaultDaysBeforeReview = 1
    }

    // MARK: - Insights
    enum Insights {
        static let minimumDecisionsForInsights = 5
    }
}
