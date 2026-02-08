import CoreData

/// Manages the Core Data stack with CloudKit integration.
final class PersistenceController {
    static let shared = PersistenceController()

    /// In-memory store for SwiftUI previews
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext

        // Create sample decisions for previews
        for i in 0..<5 {
            let decision = CDDecision(context: viewContext)
            decision.id = UUID()
            decision.title = "Sample Decision \(i + 1)"
            decision.context = "This is the context for decision \(i + 1)"
            decision.chosenOption = "Option A for decision \(i + 1)"
            decision.reasoning = "I chose this because of reason \(i + 1)"
            decision.confidenceLevel = Int16.random(in: 1...10)
            decision.expectedOutcome = "I expect outcome \(i + 1) to happen"
            decision.category = DecisionCategory.allCases.randomElement() ?? .personal
            decision.status = i < 3 ? .pending : .reviewed
            decision.reviewDate = Date.daysFromNow(Int.random(in: -10...60))
            decision.createdAt = Date()
            decision.updatedAt = Date()

            if decision.status == .reviewed {
                let outcome = CDOutcome(context: viewContext)
                outcome.id = UUID()
                outcome.whatHappened = "This is what actually happened for decision \(i + 1)"
                outcome.satisfactionRating = Int16.random(in: 1...10)
                outcome.lessonsLearned = "I learned something from decision \(i + 1)"
                outcome.wasExpectedOutcome = Bool.random()
                outcome.createdAt = Date()
                outcome.decision = decision
                decision.outcome = outcome
            }
        }

        do {
            try viewContext.save()
        } catch {
            fatalError("Preview persistence error: \(error)")
        }

        return controller
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        let model = CoreDataModel.createModel()
        container = NSPersistentContainer(name: "DecisionJournal", managedObjectModel: model)

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data store failed to load: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - CRUD Operations

    func saveContext() {
        let context = container.viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error.localizedDescription)")
        }
    }

    func createDecision(
        title: String,
        context: String?,
        optionsConsidered: [String]?,
        chosenOption: String,
        reasoning: String?,
        confidenceLevel: Int,
        expectedOutcome: String,
        category: DecisionCategory,
        reviewDate: Date
    ) -> CDDecision {
        let viewContext = container.viewContext
        let decision = CDDecision(context: viewContext)
        decision.id = UUID()
        decision.title = title
        decision.context = context
        decision.optionsConsidered = optionsConsidered?.filter { !$0.isEmpty }
        decision.chosenOption = chosenOption
        decision.reasoning = reasoning
        decision.confidenceLevel = Int16(confidenceLevel)
        decision.expectedOutcome = expectedOutcome
        decision.category = category
        decision.status = .pending
        decision.reviewDate = reviewDate
        decision.createdAt = Date()
        decision.updatedAt = Date()

        saveContext()
        return decision
    }

    func logOutcome(
        for decision: CDDecision,
        whatHappened: String,
        satisfactionRating: Int,
        lessonsLearned: String?,
        wasExpectedOutcome: Bool
    ) {
        let viewContext = container.viewContext
        let outcome = CDOutcome(context: viewContext)
        outcome.id = UUID()
        outcome.whatHappened = whatHappened
        outcome.satisfactionRating = Int16(satisfactionRating)
        outcome.lessonsLearned = lessonsLearned
        outcome.wasExpectedOutcome = wasExpectedOutcome
        outcome.createdAt = Date()
        outcome.decision = decision

        decision.outcome = outcome
        decision.status = .reviewed
        decision.updatedAt = Date()

        saveContext()
    }

    func archiveDecision(_ decision: CDDecision) {
        decision.status = .archived
        decision.updatedAt = Date()
        saveContext()
    }

    func deleteDecision(_ decision: CDDecision) {
        let viewContext = container.viewContext
        viewContext.delete(decision)
        saveContext()
    }

    func deleteAllData() {
        let viewContext = container.viewContext
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "CDDecision")
        let batchDelete = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        do {
            try viewContext.execute(batchDelete)
            saveContext()
        } catch {
            print("Error deleting all data: \(error.localizedDescription)")
        }
    }
}
