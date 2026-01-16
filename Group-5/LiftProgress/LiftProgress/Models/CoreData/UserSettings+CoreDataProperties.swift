import Foundation
import CoreData

extension UserSettings {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserSettings> {
        return NSFetchRequest<UserSettings>(entityName: "UserSettings")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var useMetricSystem: Bool
    @NSManaged public var defaultRestTime: Int32

} 