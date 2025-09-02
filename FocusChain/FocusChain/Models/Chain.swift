import CoreData

@objc(Chain)
public class Chain: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var currentNumber: Int32
    @NSManaged public var highestNumber: Int32
    @NSManaged public var coldChainCount: Int32
    @NSManaged public var lastUpdated: Date
    @NSManaged public var sessions: Set<FocusSession>?
}

extension Chain {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Chain> {
        return NSFetchRequest<Chain>(entityName: "Chain")
    }
}