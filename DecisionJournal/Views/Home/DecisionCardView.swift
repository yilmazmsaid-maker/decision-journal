import SwiftUI

/// A card displaying a decision summary in the list.
struct DecisionCardView: View {
    let decision: CDDecision

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Title + Category
            HStack(alignment: .top) {
                Text(decision.title)
                    .font(.headline)
                    .lineLimit(2)

                Spacer()

                CategoryTag(category: decision.category)
            }

            // Chosen option
            Text(decision.chosenOption)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            // Confidence meter
            HStack(spacing: 8) {
                Text("Confidence")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                ConfidenceMeter(value: Int(decision.confidenceLevel))
                    .frame(maxWidth: 120)
                Text("\(decision.confidenceLevel)/10")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
            }

            // Bottom row: review date + status
            HStack {
                // Review date
                Image(systemName: "calendar")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(decision.reviewDate.reviewRelativeString)
                    .font(.caption)
                    .foregroundStyle(decision.reviewDate.isOverdue ? AppConstants.Colors.warning : .secondary)

                Spacer()

                // Status badge
                StatusBadge(decision: decision)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
    }
}

/// Small status badge for decision cards.
struct StatusBadge: View {
    let decision: CDDecision

    var body: some View {
        Text(decision.displayStatus)
            .font(.caption2)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(statusColor.opacity(0.15))
            .foregroundStyle(statusColor)
            .clipShape(Capsule())
    }

    private var statusColor: Color {
        if decision.needsReview {
            return AppConstants.Colors.warning
        }
        return decision.status.color
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let request = CDDecision.fetchAllRequest()
    let decisions = try! context.fetch(request)

    return ScrollView {
        VStack(spacing: 12) {
            ForEach(decisions, id: \.id) { decision in
                DecisionCardView(decision: decision)
            }
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
