import Foundation

/// Computes calibration scores and insights from reviewed decisions.
struct CalibrationService {

    // MARK: - Calibration Score

    /// Calculates the calibration score from reviewed decisions.
    /// Returns a value 0-100 representing how well-calibrated the user is.
    /// A perfectly calibrated person has confidence levels that match their outcome satisfaction.
    static func calibrationScore(from decisions: [CDDecision]) -> Double? {
        let reviewed = decisions.filter { $0.status == .reviewed && $0.outcome != nil }
        guard reviewed.count >= AppConstants.Insights.minimumDecisionsForInsights else {
            return nil
        }

        var totalDifference: Double = 0

        for decision in reviewed {
            guard let outcome = decision.outcome else { continue }
            let confidence = Double(decision.confidenceLevel) / 10.0  // Normalize to 0.1 - 1.0
            let satisfaction = Double(outcome.satisfactionRating) / 10.0
            let difference = abs(confidence - satisfaction)
            totalDifference += difference
        }

        let avgDifference = totalDifference / Double(reviewed.count)
        // Convert to a 0-100 score where 100 = perfectly calibrated
        let score = max(0, (1.0 - avgDifference) * 100)
        return score
    }

    // MARK: - Confidence Analysis

    enum ConfidenceBias {
        case overconfident
        case underconfident
        case wellCalibrated

        var description: String {
            switch self {
            case .overconfident: return "Overconfident"
            case .underconfident: return "Underconfident"
            case .wellCalibrated: return "Well Calibrated"
            }
        }

        var detail: String {
            switch self {
            case .overconfident:
                return "Your confidence tends to be higher than your outcomes. Consider more cautious assessments."
            case .underconfident:
                return "Your confidence tends to be lower than your outcomes. You may be underselling yourself!"
            case .wellCalibrated:
                return "Your confidence levels closely match your outcomes. Great self-awareness!"
            }
        }
    }

    /// Determines if the user tends to be overconfident, underconfident, or well-calibrated.
    static func confidenceBias(from decisions: [CDDecision]) -> ConfidenceBias? {
        let reviewed = decisions.filter { $0.status == .reviewed && $0.outcome != nil }
        guard reviewed.count >= AppConstants.Insights.minimumDecisionsForInsights else {
            return nil
        }

        let avgConfidence = reviewed.map { Double($0.confidenceLevel) }.reduce(0, +) / Double(reviewed.count)
        let avgSatisfaction = reviewed.compactMap { $0.outcome?.satisfactionRating }
            .map { Double($0) }
            .reduce(0, +) / Double(reviewed.count)

        let difference = avgConfidence - avgSatisfaction

        if difference > 1.0 {
            return .overconfident
        } else if difference < -1.0 {
            return .underconfident
        } else {
            return .wellCalibrated
        }
    }

    // MARK: - Category Breakdown

    struct CategoryInsight: Identifiable {
        let id = UUID()
        let category: DecisionCategory
        let count: Int
        let avgConfidence: Double
        let avgSatisfaction: Double
        let accuracyRate: Double  // % where outcome matched expectation
    }

    /// Breakdown of performance by category.
    static func categoryBreakdown(from decisions: [CDDecision]) -> [CategoryInsight] {
        let reviewed = decisions.filter { $0.status == .reviewed && $0.outcome != nil }

        let grouped = Dictionary(grouping: reviewed) { $0.category }

        return grouped.compactMap { category, decisions in
            guard !decisions.isEmpty else { return nil }

            let avgConf = decisions.map { Double($0.confidenceLevel) }.reduce(0, +) / Double(decisions.count)
            let avgSat = decisions.compactMap { $0.outcome?.satisfactionRating }
                .map { Double($0) }
                .reduce(0, +) / Double(decisions.count)
            let matchCount = decisions.filter { $0.outcome?.wasExpectedOutcome == true }.count
            let accuracy = Double(matchCount) / Double(decisions.count) * 100

            return CategoryInsight(
                category: category,
                count: decisions.count,
                avgConfidence: avgConf,
                avgSatisfaction: avgSat,
                accuracyRate: accuracy
            )
        }
        .sorted { $0.count > $1.count }
    }

    // MARK: - Recent Accuracy

    /// Accuracy of the last N reviewed decisions.
    static func recentAccuracy(from decisions: [CDDecision], count: Int = 10) -> Double? {
        let reviewed = decisions
            .filter { $0.status == .reviewed && $0.outcome != nil }
            .sorted { ($0.outcome?.createdAt ?? .distantPast) > ($1.outcome?.createdAt ?? .distantPast) }

        let recent = Array(reviewed.prefix(count))
        guard recent.count >= AppConstants.Insights.minimumDecisionsForInsights else {
            return nil
        }

        let matchCount = recent.filter { $0.outcome?.wasExpectedOutcome == true }.count
        return Double(matchCount) / Double(recent.count) * 100
    }

    // MARK: - Stats Summary

    struct StatsSummary {
        let totalDecisions: Int
        let pendingCount: Int
        let reviewedCount: Int
        let archivedCount: Int
        let needsReviewCount: Int
    }

    static func statsSummary(from decisions: [CDDecision]) -> StatsSummary {
        StatsSummary(
            totalDecisions: decisions.count,
            pendingCount: decisions.filter { $0.status == .pending }.count,
            reviewedCount: decisions.filter { $0.status == .reviewed }.count,
            archivedCount: decisions.filter { $0.status == .archived }.count,
            needsReviewCount: decisions.filter { $0.needsReview }.count
        )
    }
}
