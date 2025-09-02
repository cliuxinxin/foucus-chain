import CoreData

@objc(ExceptionRule)
public class ExceptionRule: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var exceptionType: String
    @NSManaged public var isAllowed: Bool
    @NSManaged public var createdAt: Date
    @NSManaged public var usedCount: Int32
}

extension ExceptionRule {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ExceptionRule> {
        return NSFetchRequest<ExceptionRule>(entityName: "ExceptionRule")
    }
}