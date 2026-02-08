import SwiftUI

/// Full detail view for a single decision.
struct DecisionDetailView: View {
    @ObservedObject var decision: CDDecision
    @State private var showLogOutcome = false
    @State private var showArchiveAlert = false
    var onUpdate: (() -> Void)?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                headerSection

                // Decision details
                decisionSection

                // Expectation
                expectationSection

                // Outcome (if reviewed)
                if let outcome = decision.outcome {
                    outcomeSection(outcome)
                }

                // Action button
                if decision.status == .pending {
                    actionSection
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Decision")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    if decision.status == .pending {
                        Button {
                            showArchiveAlert = true
                        } label: {
                            Label("Archive", systemImage: "archivebox")
                        }
                    }

                    ShareLink(item: shareText) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showLogOutcome) {
            LogOutcomeView(decision: decision) {
                onUpdate?()
            }
        }
        .alert("Archive Decision?", isPresented: $showArchiveAlert) {
            Button("Archive", role: .destructive) {
                PersistenceController.shared.archiveDecision(decision)
                onUpdate?()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Archived decisions will no longer trigger review reminders.")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(decision.title)
                .font(.title2)
                .fontWeight(.bold)

            HStack(spacing: 12) {
                CategoryTag(category: decision.category)
                StatusBadge(decision: decision)
            }

            Text("Created \(decision.createdAt.shortFormatted)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Decision Section

    private var decisionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // What I Decided
            DetailCard(title: "What I Decided", icon: "checkmark.circle.fill") {
                Text(decision.chosenOption)
                    .font(.body)
            }

            // Confidence
            DetailCard(title: "Confidence Level", icon: "gauge.medium") {
                HStack {
                    ConfidenceMeter(value: Int(decision.confidenceLevel))
                    Text("\(decision.confidenceLevel)/10")
                        .font(.headline)
                        .fontWeight(.bold)
                }
            }

            // Reasoning
            if let reasoning = decision.reasoning, !reasoning.isEmpty {
                DetailCard(title: "My Reasoning", icon: "brain.head.profile") {
                    Text(reasoning)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }

            // Options considered
            if let options = decision.optionsConsidered, !options.isEmpty {
                DetailCard(title: "Options Considered", icon: "list.bullet") {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(options, id: \.self) { option in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 5))
                                    .foregroundStyle(.secondary)
                                    .padding(.top, 6)
                                Text(option)
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            // Context
            if let context = decision.context, !context.isEmpty {
                DetailCard(title: "Context", icon: "doc.text") {
                    Text(context)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Expectation Section

    private var expectationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            DetailCard(title: "What I Expected", icon: "sparkles") {
                Text(decision.expectedOutcome)
                    .font(.body)
            }

            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .foregroundStyle(.secondary)
                Text(decision.reviewDate.reviewRelativeString)
                    .font(.subheadline)
                    .foregroundStyle(decision.reviewDate.isOverdue ? AppConstants.Colors.warning : .secondary)
            }
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Outcome Section

    private func outcomeSection(_ outcome: CDOutcome) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()

            Text("Outcome")
                .font(.title3)
                .fontWeight(.bold)

            DetailCard(title: "What Actually Happened", icon: "flag.fill") {
                Text(outcome.whatHappened)
                    .font(.body)
            }

            DetailCard(title: "Satisfaction", icon: "face.smiling") {
                HStack {
                    ConfidenceMeter(value: Int(outcome.satisfactionRating))
                    Text("\(outcome.satisfactionRating)/10")
                        .font(.headline)
                        .fontWeight(.bold)
                }
            }

            // Match indicator
            HStack(spacing: 8) {
                Image(systemName: outcome.wasExpectedOutcome ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(outcome.wasExpectedOutcome ? .green : .orange)
                Text(outcome.wasExpectedOutcome
                    ? "Outcome matched expectations"
                    : "Outcome differed from expectations")
                    .font(.subheadline)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            if let lessons = outcome.lessonsLearned, !lessons.isEmpty {
                DetailCard(title: "Lessons Learned", icon: "lightbulb.fill") {
                    Text(lessons)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Action Section

    private var actionSection: some View {
        VStack(spacing: 12) {
            if decision.needsReview {
                Button {
                    showLogOutcome = true
                } label: {
                    Label("Log Outcome", systemImage: "pencil.and.list.clipboard")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppConstants.Colors.primary)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            } else {
                Button {
                    showLogOutcome = true
                } label: {
                    Label("Log Outcome Early", systemImage: "pencil.and.list.clipboard")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .foregroundStyle(AppConstants.Colors.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Share

    private var shareText: String {
        var text = "Decision: \(decision.title)\n"
        text += "Category: \(decision.category.rawValue)\n"
        text += "Decided: \(decision.chosenOption)\n"
        text += "Confidence: \(decision.confidenceLevel)/10\n"
        text += "Expected: \(decision.expectedOutcome)\n"

        if let outcome = decision.outcome {
            text += "\nOutcome: \(outcome.whatHappened)\n"
            text += "Satisfaction: \(outcome.satisfactionRating)/10\n"
            if let lessons = outcome.lessonsLearned {
                text += "Lessons: \(lessons)\n"
            }
        }

        return text
    }
}

// MARK: - Detail Card

struct DetailCard<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(AppConstants.Colors.primary)
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
            }
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let request = CDDecision.fetchAllRequest()
    let decisions = try! context.fetch(request)

    return NavigationStack {
        DecisionDetailView(decision: decisions.first!)
    }
}
