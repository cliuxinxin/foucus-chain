import CoreData

@objc(FocusSession)
public class FocusSession: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var startTime: Date
    @NSManaged public var endTime: Date?
    @NSManaged public var duration: Double
    @NSManaged public var status: String // "completed", "abandoned", "coldChain"
    @NSManaged public var chainNumber: Int32
    @NSManaged public var exceptionType: String?
    @NSManaged public var notes: String?
}

extension FocusSession {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<FocusSession> {
        return NSFetchRequest<FocusSession>(entityName: "FocusSession")
    }
}