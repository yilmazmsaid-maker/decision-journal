import SwiftUI

/// Form for recording what actually happened after a decision.
struct LogOutcomeView: View {
    let decision: CDDecision
    var onSave: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    @State private var whatHappened: String = ""
    @State private var satisfactionRating: Double = 5
    @State private var wasExpectedOutcome: Bool = false
    @State private var lessonsLearned: String = ""
    @State private var showValidationError: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                // Decision context reminder
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(decision.title)
                            .font(.headline)
                        Text("You expected: \(decision.expectedOutcome)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        HStack {
                            Text("Confidence was:")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            ConfidenceMeter(value: Int(decision.confidenceLevel))
                                .frame(maxWidth: 80)
                            Text("\(decision.confidenceLevel)/10")
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                    }
                } header: {
                    Text("Your Decision")
                }

                // What happened
                Section {
                    TextField(
                        "What actually happened?",
                        text: $whatHappened,
                        axis: .vertical
                    )
                    .lineLimit(3...8)

                    if showValidationError && whatHappened.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("This field is required")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("What Actually Happened?")
                }

                // Satisfaction
                Section {
                    ConfidenceSlider(
                        label: "Satisfaction",
                        value: $satisfactionRating,
                        minLabel: "Very Unsatisfied",
                        maxLabel: "Very Satisfied"
                    )
                } header: {
                    Text("How satisfied are you?")
                }

                // Match expectation
                Section {
                    Toggle("Outcome matched my expectation", isOn: $wasExpectedOutcome)
                } header: {
                    Text("Did it match?")
                }

                // Lessons learned
                Section {
                    TextField(
                        "What did you learn from this?",
                        text: $lessonsLearned,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                } header: {
                    Text("Lessons Learned")
                } footer: {
                    Text("Optional — reflect on what this experience taught you.")
                }
            }
            .navigationTitle("Log Outcome")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveOutcome()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func saveOutcome() {
        showValidationError = true

        let trimmed = whatHappened.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        PersistenceController.shared.logOutcome(
            for: decision,
            whatHappened: trimmed,
            satisfactionRating: Int(satisfactionRating),
            lessonsLearned: lessonsLearned.isEmpty ? nil : lessonsLearned.trimmingCharacters(in: .whitespacesAndNewlines),
            wasExpectedOutcome: wasExpectedOutcome
        )

        // Cancel the review notification since outcome is logged
        NotificationService.shared.cancelNotification(for: decision.id)

        onSave?()
        dismiss()
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let request = CDDecision.fetchPendingRequest()
    let decisions = try! context.fetch(request)

    return LogOutcomeView(decision: decisions.first!)
}
