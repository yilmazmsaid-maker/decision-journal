import SwiftUI

/// Dashboard showing calibration score and decision-making patterns.
struct InsightsView: View {
    @StateObject private var viewModel = InsightsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                if viewModel.hasEnoughData {
                    insightsContent
                } else {
                    insufficientDataView
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Insights")
            .onAppear {
                viewModel.loadInsights()
            }
            .refreshable {
                viewModel.loadInsights()
            }
        }
    }

    // MARK: - Insights Content

    private var insightsContent: some View {
        VStack(spacing: 16) {
            // Calibration Score
            if let score = viewModel.calibrationScore {
                calibrationCard(score: score)
            }

            // Confidence Bias
            if let bias = viewModel.confidenceBias {
                biasCard(bias: bias)
            }

            // Recent Accuracy
            if let accuracy = viewModel.recentAccuracy {
                accuracyCard(accuracy: accuracy)
            }

            // Category Breakdown
            if !viewModel.categoryBreakdown.isEmpty {
                categoryBreakdownCard
            }

            // Stats summary
            if let stats = viewModel.stats {
                statsCard(stats: stats)
            }
        }
        .padding()
    }

    // MARK: - Calibration Card

    private func calibrationCard(score: Double) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "target")
                    .foregroundStyle(AppConstants.Colors.primary)
                Text("Calibration Score")
                    .font(.headline)
                Spacer()
            }

            Text("\(Int(score))%")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundStyle(calibrationColor(score))

            Text("Your confidence levels match outcomes \(Int(score))% of the time")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            // Score scale
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(calibrationColor(score))
                        .frame(width: geo.size.width * score / 100, height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Bias Card

    private func biasCard(bias: CalibrationService.ConfidenceBias) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundStyle(AppConstants.Colors.primary)
                Text("Confidence Analysis")
                    .font(.headline)
                Spacer()
            }

            HStack {
                Image(systemName: biasIcon(bias))
                    .font(.title2)
                    .foregroundStyle(biasColor(bias))
                VStack(alignment: .leading, spacing: 2) {
                    Text(bias.description)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text(bias.detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Accuracy Card

    private func accuracyCard(accuracy: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(AppConstants.Colors.primary)
                Text("Recent Accuracy")
                    .font(.headline)
                Spacer()
                Text("\(Int(accuracy))%")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(accuracy >= 50 ? AppConstants.Colors.success : AppConstants.Colors.warning)
            }

            Text("Last 10 decisions — outcomes matched expectations")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Category Breakdown

    private var categoryBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundStyle(AppConstants.Colors.primary)
                Text("By Category")
                    .font(.headline)
                Spacer()
            }

            ForEach(viewModel.categoryBreakdown) { insight in
                HStack(spacing: 12) {
                    CategoryTag(category: insight.category)

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(insight.count) decisions")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("Accuracy: \(Int(insight.accuracyRate))%")
                            .font(.caption2)
                            .foregroundStyle(insight.accuracyRate >= 50 ? .green : .orange)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Stats Card

    private func statsCard(stats: CalibrationService.StatsSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "number")
                    .foregroundStyle(AppConstants.Colors.primary)
                Text("Overview")
                    .font(.headline)
                Spacer()
            }

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 12) {
                StatCell(label: "Total", value: "\(stats.totalDecisions)", color: AppConstants.Colors.primary)
                StatCell(label: "Pending", value: "\(stats.pendingCount)", color: .blue)
                StatCell(label: "Reviewed", value: "\(stats.reviewedCount)", color: .green)
                StatCell(label: "Needs Review", value: "\(stats.needsReviewCount)", color: AppConstants.Colors.warning)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Insufficient Data

    private var insufficientDataView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("Not Enough Data Yet")
                .font(.headline)

            Text("Log at least \(AppConstants.Insights.minimumDecisionsForInsights) decisions and review their outcomes to unlock your calibration insights.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            if let stats = viewModel.stats {
                Text("\(stats.reviewedCount) of \(AppConstants.Insights.minimumDecisionsForInsights) reviewed decisions")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Spacer()
        }
        .padding()
    }

    // MARK: - Helpers

    private func calibrationColor(_ score: Double) -> Color {
        switch score {
        case 80...100: return AppConstants.Colors.success
        case 60..<80: return .blue
        case 40..<60: return AppConstants.Colors.warning
        default: return AppConstants.Colors.danger
        }
    }

    private func biasIcon(_ bias: CalibrationService.ConfidenceBias) -> String {
        switch bias {
        case .overconfident: return "arrow.up.circle.fill"
        case .underconfident: return "arrow.down.circle.fill"
        case .wellCalibrated: return "checkmark.circle.fill"
        }
    }

    private func biasColor(_ bias: CalibrationService.ConfidenceBias) -> Color {
        switch bias {
        case .overconfident: return .orange
        case .underconfident: return .blue
        case .wellCalibrated: return .green
        }
    }
}

// MARK: - Stat Cell

struct StatCell: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    InsightsView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
