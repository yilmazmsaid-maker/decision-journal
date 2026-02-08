import CoreData

/// Programmatic Core Data model definition.
/// This avoids the need for .xcdatamodeld files and keeps the model in code.
enum CoreDataModel {
    static func createModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        // MARK: - Decision Entity
        let decisionEntity = NSEntityDescription()
        decisionEntity.name = "CDDecision"
        decisionEntity.managedObjectClassName = "CDDecision"

        let decisionId = NSAttributeDescription()
        decisionId.name = "id"
        decisionId.attributeType = .UUIDAttributeType
        decisionId.isOptional = false

        let title = NSAttributeDescription()
        title.name = "title"
        title.attributeType = .stringAttributeType
        title.isOptional = false

        let context = NSAttributeDescription()
        context.name = "context"
        context.attributeType = .stringAttributeType
        context.isOptional = true

        let optionsConsidered = NSAttributeDescription()
        optionsConsidered.name = "optionsConsidered"
        optionsConsidered.attributeType = .transformableAttributeType
        optionsConsidered.valueTransformerName = "NSSecureUnarchiveFromDataTransformerName"
        optionsConsidered.isOptional = true

        let chosenOption = NSAttributeDescription()
        chosenOption.name = "chosenOption"
        chosenOption.attributeType = .stringAttributeType
        chosenOption.isOptional = false

        let reasoning = NSAttributeDescription()
        reasoning.name = "reasoning"
        reasoning.attributeType = .stringAttributeType
        reasoning.isOptional = true

        let confidenceLevel = NSAttributeDescription()
        confidenceLevel.name = "confidenceLevel"
        confidenceLevel.attributeType = .integer16AttributeType
        confidenceLevel.isOptional = false
        confidenceLevel.defaultValue = 5

        let expectedOutcome = NSAttributeDescription()
        expectedOutcome.name = "expectedOutcome"
        expectedOutcome.attributeType = .stringAttributeType
        expectedOutcome.isOptional = false

        let categoryRaw = NSAttributeDescription()
        categoryRaw.name = "categoryRaw"
        categoryRaw.attributeType = .stringAttributeType
        categoryRaw.isOptional = false
        categoryRaw.defaultValue = "Other"

        let statusRaw = NSAttributeDescription()
        statusRaw.name = "statusRaw"
        statusRaw.attributeType = .stringAttributeType
        statusRaw.isOptional = false
        statusRaw.defaultValue = "Pending"

        let reviewDate = NSAttributeDescription()
        reviewDate.name = "reviewDate"
        reviewDate.attributeType = .dateAttributeType
        reviewDate.isOptional = false

        let createdAt = NSAttributeDescription()
        createdAt.name = "createdAt"
        createdAt.attributeType = .dateAttributeType
        createdAt.isOptional = false

        let updatedAt = NSAttributeDescription()
        updatedAt.name = "updatedAt"
        updatedAt.attributeType = .dateAttributeType
        updatedAt.isOptional = false

        // MARK: - Outcome Entity
        let outcomeEntity = NSEntityDescription()
        outcomeEntity.name = "CDOutcome"
        outcomeEntity.managedObjectClassName = "CDOutcome"

        let outcomeId = NSAttributeDescription()
        outcomeId.name = "id"
        outcomeId.attributeType = .UUIDAttributeType
        outcomeId.isOptional = false

        let whatHappened = NSAttributeDescription()
        whatHappened.name = "whatHappened"
        whatHappened.attributeType = .stringAttributeType
        whatHappened.isOptional = false

        let satisfactionRating = NSAttributeDescription()
        satisfactionRating.name = "satisfactionRating"
        satisfactionRating.attributeType = .integer16AttributeType
        satisfactionRating.isOptional = false
        satisfactionRating.defaultValue = 5

        let lessonsLearned = NSAttributeDescription()
        lessonsLearned.name = "lessonsLearned"
        lessonsLearned.attributeType = .stringAttributeType
        lessonsLearned.isOptional = true

        let wasExpectedOutcome = NSAttributeDescription()
        wasExpectedOutcome.name = "wasExpectedOutcome"
        wasExpectedOutcome.attributeType = .booleanAttributeType
        wasExpectedOutcome.isOptional = false
        wasExpectedOutcome.defaultValue = false

        let outcomeCreatedAt = NSAttributeDescription()
        outcomeCreatedAt.name = "createdAt"
        outcomeCreatedAt.attributeType = .dateAttributeType
        outcomeCreatedAt.isOptional = false

        // MARK: - Relationships
        let decisionToOutcome = NSRelationshipDescription()
        decisionToOutcome.name = "outcome"
        decisionToOutcome.destinationEntity = outcomeEntity
        decisionToOutcome.minCount = 0
        decisionToOutcome.maxCount = 1
        decisionToOutcome.deleteRule = .cascadeDeleteRule
        decisionToOutcome.isOptional = true

        let outcomeToDecision = NSRelationshipDescription()
        outcomeToDecision.name = "decision"
        outcomeToDecision.destinationEntity = decisionEntity
        outcomeToDecision.minCount = 1
        outcomeToDecision.maxCount = 1
        outcomeToDecision.deleteRule = .nullifyDeleteRule
        outcomeToDecision.isOptional = false

        decisionToOutcome.inverseRelationship = outcomeToDecision
        outcomeToDecision.inverseRelationship = decisionToOutcome

        // Set properties
        decisionEntity.properties = [
            decisionId, title, context, optionsConsidered, chosenOption,
            reasoning, confidenceLevel, expectedOutcome, categoryRaw,
            statusRaw, reviewDate, createdAt, updatedAt, decisionToOutcome
        ]

        outcomeEntity.properties = [
            outcomeId, whatHappened, satisfactionRating, lessonsLearned,
            wasExpectedOutcome, outcomeCreatedAt, outcomeToDecision
        ]

        model.entities = [decisionEntity, outcomeEntity]
        return model
    }
}
