import Foundation

extension Date {
    /// Returns a human-readable relative time string for review dates.
    /// E.g., "Review in 3 days", "Overdue by 2 days", "Review today"
    var reviewRelativeString: String {
        let calendar = Calendar.current
        let now = Date()
        let startOfToday = calendar.startOfDay(for: now)
        let startOfTarget = calendar.startOfDay(for: self)
        let components = calendar.dateComponents([.day], from: startOfToday, to: startOfTarget)
        let days = components.day ?? 0

        if days > 1 {
            return "Review in \(days) days"
        } else if days == 1 {
            return "Review tomorrow"
        } else if days == 0 {
            return "Review today"
        } else if days == -1 {
            return "Overdue by 1 day"
        } else {
            return "Overdue by \(abs(days)) days"
        }
    }

    /// Whether the review date has passed
    var isOverdue: Bool {
        self < Calendar.current.startOfDay(for: Date())
    }

    /// Short formatted date string
    var shortFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }

    /// Days from now
    static func daysFromNow(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
    }
}
