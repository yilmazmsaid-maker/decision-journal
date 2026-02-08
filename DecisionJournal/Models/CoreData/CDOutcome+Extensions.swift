import CoreData
import Foundation

@objc(CDOutcome)
public class CDOutcome: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var whatHappened: String
    @NSManaged public var satisfactionRating: Int16
    @NSManaged public var lessonsLearned: String?
    @NSManaged public var wasExpectedOutcome: Bool
    @NSManaged public var createdAt: Date
    @NSManaged public var decision: CDDecision?
}
