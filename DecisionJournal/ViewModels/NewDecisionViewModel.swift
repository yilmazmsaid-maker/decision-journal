import Foundation

/// Manages state for creating or editing a decision.
@MainActor
final class NewDecisionViewModel: ObservableObject {
    // Section 1: The Basics
    @Published var title: String = ""
    @Published var category: DecisionCategory = .personal

    // Section 2: Context
    @Published var context: String = ""
    @Published var optionsConsidered: [String] = [""]
    @Published var chosenOption: String = ""

    // Section 3: Your Thinking
    @Published var reasoning: String = ""
    @Published var confidenceLevel: Double = 5
    @Published var expectedOutcome: String = ""

    // Section 4: Follow-up
    @Published var reviewDate: Date = Date.daysFromNow(AppConstants.ReviewPresets.thirtyDays)

    // Validation
    @Published var showValidationErrors: Bool = false

    private let persistence: PersistenceController

    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }

    // MARK: - Options Management

    func addOption() {
        optionsConsidered.append("")
    }

    func removeOption(at index: Int) {
        guard optionsConsidered.count > 1 else { return }
        optionsConsidered.remove(at: index)
    }

    // MARK: - Review Date Presets

    func setReviewPreset(days: Int) {
        reviewDate = Date.daysFromNow(days)
    }

    // MARK: - Validation

    var titleError: String? {
        guard showValidationErrors else { return nil }
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Title is required"
        }
        if title.count > AppConstants.Limits.titleMaxLength {
            return "Title must be \(AppConstants.Limits.titleMaxLength) characters or less"
        }
        return nil
    }

    var chosenOptionError: String? {
        guard showValidationErrors else { return nil }
        if chosenOption.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "What you decided is required"
        }
        return nil
    }

    var expectedOutcomeError: String? {
        guard showValidationErrors else { return nil }
        if expectedOutcome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Expected outcome is required"
        }
        if expectedOutcome.count > AppConstants.Limits.expectedOutcomeMaxLength {
            return "Expected outcome must be \(AppConstants.Limits.expectedOutcomeMaxLength) characters or less"
        }
        return nil
    }

    var reviewDateError: String? {
        guard showValidationErrors else { return nil }
        if reviewDate <= Date() {
            return "Review date must be in the future"
        }
        return nil
    }

    var isValid: Bool {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedChosen = chosenOption.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedExpected = expectedOutcome.trimmingCharacters(in: .whitespacesAndNewlines)

        return !trimmedTitle.isEmpty
            && trimmedTitle.count <= AppConstants.Limits.titleMaxLength
            && !trimmedChosen.isEmpty
            && !trimmedExpected.isEmpty
            && trimmedExpected.count <= AppConstants.Limits.expectedOutcomeMaxLength
            && reviewDate > Date()
    }

    var hasUnsavedData: Bool {
        !title.isEmpty || !context.isEmpty || !chosenOption.isEmpty ||
        !reasoning.isEmpty || !expectedOutcome.isEmpty
    }

    // MARK: - Save

    func save() -> CDDecision? {
        showValidationErrors = true
        guard isValid else { return nil }

        let decision = persistence.createDecision(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            context: context.isEmpty ? nil : context.trimmingCharacters(in: .whitespacesAndNewlines),
            optionsConsidered: optionsConsidered.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty },
            chosenOption: chosenOption.trimmingCharacters(in: .whitespacesAndNewlines),
            reasoning: reasoning.isEmpty ? nil : reasoning.trimmingCharacters(in: .whitespacesAndNewlines),
            confidenceLevel: Int(confidenceLevel),
            expectedOutcome: expectedOutcome.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            reviewDate: reviewDate
        )

        // Schedule notification
        NotificationService.shared.scheduleReviewReminder(
            decisionId: decision.id,
            title: decision.title,
            reviewDate: decision.reviewDate
        )

        return decision
    }
}
