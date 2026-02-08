import CoreData
import SwiftUI

/// Drives the Home screen decision list.
@MainActor
final class DecisionListViewModel: ObservableObject {
    enum Filter: String, CaseIterable {
        case pending = "Pending"
        case reviewed = "Reviewed"
        case all = "All"
    }

    @Published var decisions: [CDDecision] = []
    @Published var selectedFilter: Filter = .pending
    @Published var searchText: String = ""

    private let persistence: PersistenceController

    init(persistence: PersistenceController = .shared) {
        self.persistence = persistence
    }

    var filteredDecisions: [CDDecision] {
        var result = decisions

        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.chosenOption.localizedCaseInsensitiveContains(searchText) ||
                ($0.context?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }

        return result
    }

    var needsReviewCount: Int {
        decisions.filter { $0.needsReview }.count
    }

    func fetchDecisions() {
        let context = persistence.container.viewContext
        let request: NSFetchRequest<CDDecision>

        switch selectedFilter {
        case .pending:
            request = CDDecision.fetchPendingRequest()
        case .reviewed:
            request = CDDecision.fetchReviewedRequest()
        case .all:
            request = CDDecision.fetchAllRequest()
        }

        do {
            decisions = try context.fetch(request)
        } catch {
            print("Failed to fetch decisions: \(error.localizedDescription)")
            decisions = []
        }
    }

    func archiveDecision(_ decision: CDDecision) {
        persistence.archiveDecision(decision)
        NotificationService.shared.cancelNotification(for: decision.id)
        fetchDecisions()
    }

    func deleteDecision(_ decision: CDDecision) {
        NotificationService.shared.cancelNotification(for: decision.id)
        persistence.deleteDecision(decision)
        fetchDecisions()
    }
}
