import Combine
import CoreData
import Foundation

protocol FavoriteLocalDataSourceProtocol {
    var favoritesDidChangePublisher: AnyPublisher<Void, Never> { get }

    func isFavorite(gameID: Int) -> Bool
    func fetchFavoriteEntities() -> [FavoriteGameEntity]
    func addFavorite(_ game: GameModel)
    func removeFavorite(gameID: Int)
}

final class CoreDataFavoriteLocalDataSource: FavoriteLocalDataSourceProtocol {
    private let stack: CoreDataStack
    private let favoritesChangedSubject = PassthroughSubject<Void, Never>()

    var favoritesDidChangePublisher: AnyPublisher<Void, Never> {
        favoritesChangedSubject.eraseToAnyPublisher()
    }

    init(stack: CoreDataStack) {
        self.stack = stack
    }

    func isFavorite(gameID: Int) -> Bool {
        let request = FavoriteGameEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))
        request.fetchLimit = 1

        do {
            let count = try stack.viewContext.count(for: request)
            return count > 0
        } catch {
            return false
        }
    }

    func fetchFavoriteEntities() -> [FavoriteGameEntity] {
        let request = FavoriteGameEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            return try stack.viewContext.fetch(request)
        } catch {
            return []
        }
    }

    func addFavorite(_ game: GameModel) {
        let context = stack.viewContext
        let existing = fetchEntity(by: game.id)
        let entity = existing ?? FavoriteGameEntity(context: context)
        let preservedCreatedAt = existing?.createdAt ?? Date()

        GameMapper.populate(entity: entity, from: game, createdAt: preservedCreatedAt)
        stack.saveContext()
        favoritesChangedSubject.send()
    }

    func removeFavorite(gameID: Int) {
        let context = stack.viewContext
        let request = FavoriteGameEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))

        do {
            let matches = try context.fetch(request)
            guard !matches.isEmpty else { return }
            matches.forEach { context.delete($0) }
            stack.saveContext()
            favoritesChangedSubject.send()
        } catch {
            assertionFailure("Gagal menghapus favorit dengan id \(gameID): \(error.localizedDescription)")
        }
    }

    private func fetchEntity(by gameID: Int) -> FavoriteGameEntity? {
        let request = FavoriteGameEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))
        request.fetchLimit = 1
        return try? stack.viewContext.fetch(request).first
    }
}
