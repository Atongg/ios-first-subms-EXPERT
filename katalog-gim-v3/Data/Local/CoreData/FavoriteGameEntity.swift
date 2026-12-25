import CoreData
import Foundation

@objc(FavoriteGameEntity)
final class FavoriteGameEntity: NSManagedObject {
    @NSManaged var id: Int64
    @NSManaged var name: String
    @NSManaged var released: String?
    @NSManaged var backgroundImage: String?
    @NSManaged var rating: Double
    @NSManaged var ratingsCount: NSNumber?
    @NSManaged var metacritic: NSNumber?
    @NSManaged var createdAt: Date
}

nonisolated extension FavoriteGameEntity {
    @nonobjc class func fetchRequest() -> NSFetchRequest<FavoriteGameEntity> {
        NSFetchRequest<FavoriteGameEntity>(entityName: "FavoriteGameEntity")
    }
}
