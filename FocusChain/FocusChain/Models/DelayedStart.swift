import CoreData

@objc(DelayedStart)
public class DelayedStart: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var delayMinutes: Int32
    @NSManaged public var scheduledTime: Date
    @NSManaged public var createdAt: Date
    @NSManaged public var status: String // "pending", "executed", "cancelled"
    @NSManaged public var wasStarted: Bool
}

extension DelayedStart {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<DelayedStart> {
        return NSFetchRequest<DelayedStart>(entityName: "DelayedStart")
    }
}