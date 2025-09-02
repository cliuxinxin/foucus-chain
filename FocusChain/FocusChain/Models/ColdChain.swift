import CoreData

@objc(ColdChain)
public class ColdChain: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var originalChainNumber: Int32
    @NSManaged public var createdAt: Date
    @NSManaged public var recoveryDays: Int32
    @NSManaged public var requiredSessions: Int32
    @NSManaged public var status: String // "active", "recovered", "expired"
}

extension ColdChain {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ColdChain> {
        return NSFetchRequest<ColdChain>(entityName: "ColdChain")
    }
}