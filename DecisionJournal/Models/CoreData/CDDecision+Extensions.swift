import CoreData
import Foundation

@objc(CDDecision)
public class CDDecision: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var context: String?
    @NSManaged public var optionsConsidered: [String]?
    @NSManaged public var chosenOption: String
    @NSManaged public var reasoning: String?
    @NSManaged public var confidenceLevel: Int16
    @NSManaged public var expectedOutcome: String
    @NSManaged public var categoryRaw: String
    @NSManaged public var statusRaw: String
    @NSManaged public var reviewDate: Date
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var outcome: CDOutcome?
}

extension CDDecision {
    var category: DecisionCategory {
        get { DecisionCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var status: DecisionStatus {
        get { DecisionStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }

    /// Whether this decision needs a review (pending + review date passed)
    var needsReview: Bool {
        status == .pending && reviewDate.isOverdue
    }

    /// Effective display status considering overdue state
    var displayStatus: String {
        if needsReview {
            return "Needs Review"
        }
        return status.rawValue
    }
}

// MARK: - Fetch Requests

extension CDDecision {
    static func fetchAllRequest(
        statusFilter: DecisionStatus? = nil,
        sortByReviewDate: Bool = true
    ) -> NSFetchRequest<CDDecision> {
        let request = NSFetchRequest<CDDecision>(entityName: "CDDecision")

        if let statusFilter {
            request.predicate = NSPredicate(format: "statusRaw == %@", statusFilter.rawValue)
        }

        if sortByReviewDate {
            request.sortDescriptors = [
                NSSortDescriptor(keyPath: \CDDecision.reviewDate, ascending: true)
            ]
        } else {
            request.sortDescriptors = [
                NSSortDescriptor(keyPath: \CDDecision.createdAt, ascending: false)
            ]
        }

        return request
    }

    static func fetchPendingRequest() -> NSFetchRequest<CDDecision> {
        let request = NSFetchRequest<CDDecision>(entityName: "CDDecision")
        request.predicate = NSPredicate(format: "statusRaw == %@", DecisionStatus.pending.rawValue)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \CDDecision.reviewDate, ascending: true)
        ]
        return request
    }

    static func fetchReviewedRequest() -> NSFetchRequest<CDDecision> {
        let request = NSFetchRequest<CDDecision>(entityName: "CDDecision")
        request.predicate = NSPredicate(format: "statusRaw == %@", DecisionStatus.reviewed.rawValue)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \CDDecision.updatedAt, ascending: false)
        ]
        return request
    }

    static func fetchNeedingReviewRequest() -> NSFetchRequest<CDDecision> {
        let request = NSFetchRequest<CDDecision>(entityName: "CDDecision")
        request.predicate = NSPredicate(
            format: "statusRaw == %@ AND reviewDate <= %@",
            DecisionStatus.pending.rawValue,
            Date() as NSDate
        )
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \CDDecision.reviewDate, ascending: true)
        ]
        return request
    }
}
