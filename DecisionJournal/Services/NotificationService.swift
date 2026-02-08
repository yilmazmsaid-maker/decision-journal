import UserNotifications
import Foundation

/// Manages local notifications for decision review reminders.
final class NotificationService {
    static let shared = NotificationService()

    private let center = UNUserNotificationCenter.current()

    private init() {}

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            return granted
        } catch {
            print("Notification authorization error: \(error.localizedDescription)")
            return false
        }
    }

    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }

    // MARK: - Schedule Notifications

    /// Schedule a review reminder for a decision.
    func scheduleReviewReminder(
        decisionId: UUID,
        title: String,
        reviewDate: Date,
        daysBefore: Int = AppConstants.Notifications.defaultDaysBeforeReview,
        hour: Int = AppConstants.Notifications.defaultReminderHour,
        minute: Int = AppConstants.Notifications.defaultReminderMinute
    ) {
        // Remove any existing notification for this decision
        cancelNotification(for: decisionId)

        // Calculate notification date
        guard let notificationDate = Calendar.current.date(
            byAdding: .day, value: -daysBefore, to: reviewDate
        ) else { return }

        // Don't schedule if the date has already passed
        guard notificationDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Time to review your decision"
        content.body = "\(title) — How did it turn out?"
        content.sound = .default
        content.userInfo = ["decisionId": decisionId.uuidString]

        // Set up trigger for the specific date/time
        var dateComponents = Calendar.current.dateComponents(
            [.year, .month, .day], from: notificationDate
        )
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents, repeats: false
        )

        let request = UNNotificationRequest(
            identifier: notificationIdentifier(for: decisionId),
            content: content,
            trigger: trigger
        )

        center.add(request) { error in
            if let error {
                print("Failed to schedule notification: \(error.localizedDescription)")
            }
        }
    }

    /// Cancel a scheduled notification for a decision.
    func cancelNotification(for decisionId: UUID) {
        center.removePendingNotificationRequests(
            withIdentifiers: [notificationIdentifier(for: decisionId)]
        )
    }

    /// Cancel all pending notifications.
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }

    // MARK: - Helpers

    private func notificationIdentifier(for decisionId: UUID) -> String {
        "decision-review-\(decisionId.uuidString)"
    }
}
