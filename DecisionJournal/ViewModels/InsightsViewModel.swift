import CoreData
import Foundation

/// Drives the Insights/Calibration dashboard.
@MainActor
final class InsightsViewModel: ObservableObject {
    @Published var calibrationScore: Double?
    @Published var confidenceBias: CalibrationService.ConfidenceBias?
    @Published var categoryBreakdown: [CalibrationService.CategoryInsight] = []
    @Published var recentAccuracy: Double?
    @Published var stats: CalibrationService.StatsSummary?
    @Published var hasEnoughData: Bool = false

    private let persistence: PersistenceController

    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }

    func loadInsights() {
        let context = persistence.container.viewContext
        let request = CDDecision.fetchAllRequest(statusFilter: nil, sortByReviewDate: false)

        do {
            let decisions = try context.fetch(request)

            stats = CalibrationService.statsSummary(from: decisions)
            calibrationScore = CalibrationService.calibrationScore(from: decisions)
            confidenceBias = CalibrationService.confidenceBias(from: decisions)
            categoryBreakdown = CalibrationService.categoryBreakdown(from: decisions)
            recentAccuracy = CalibrationService.recentAccuracy(from: decisions)

            let reviewedCount = decisions.filter { $0.status == .reviewed && $0.outcome != nil }.count
            hasEnoughData = reviewedCount >= AppConstants.Insights.minimumDecisionsForInsights
        } catch {
            print("Failed to load insights: \(error.localizedDescription)")
        }
    }
}
