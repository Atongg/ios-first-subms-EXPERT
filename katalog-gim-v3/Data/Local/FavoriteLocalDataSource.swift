import CoreData
import Foundation
@preconcurrency import RxSwift

protocol FavoriteLocalDataSourceProtocol {
    var favoritesDidChangeObservable: Observable<Void> { get }

    func isFavorite(gameID: Int) -> Observable<Bool>
    func fetchFavoriteEntities() -> Observable<[FavoriteGameEntity]>
    func addFavorite(_ game: GameModel) -> Observable<Bool>
    func removeFavorite(gameID: Int) -> Observable<Bool>
}

nonisolated final class CoreDataFavoriteLocalDataSource: FavoriteLocalDataSourceProtocol {
    private let stack: CoreDataStack
    private let favoritesChangedSubject = PublishSubject<Void>()

    var favoritesDidChangeObservable: Observable<Void> {
        favoritesChangedSubject.asObservable()
    }

    init(stack: CoreDataStack) {
        self.stack = stack
    }

    func isFavorite(gameID: Int) -> Observable<Bool> {
        let context = stack.viewContext
        return Observable.create { observer in
            context.perform {
                let request = FavoriteGameEntity.fetchRequest()
                request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))
                request.fetchLimit = 1

                do {
                    let count = try context.count(for: request)
                    observer.onNext(count > 0)
                } catch {
                    observer.onNext(false)
                }
                observer.onCompleted()
            }
            return Disposables.create()
        }
    }

    func fetchFavoriteEntities() -> Observable<[FavoriteGameEntity]> {
        let context = stack.viewContext
        return Observable.create { observer in
            context.perform {
                let request = FavoriteGameEntity.fetchRequest()
                request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

                do {
                    let entities = try context.fetch(request)
                    observer.onNext(entities)
                } catch {
                    observer.onNext([])
                }
                observer.onCompleted()
            }
            return Disposables.create()
        }
    }

    func addFavorite(_ game: GameModel) -> Observable<Bool> {
        let stack = self.stack
        let subject = self.favoritesChangedSubject
        return Observable.create { observer in
            let context = stack.viewContext
            context.perform {
                let existing = Self.fetchEntity(by: game.id, in: context)
                let entity = existing ?? FavoriteGameEntity(context: context)
                let preservedCreatedAt = existing?.createdAt ?? Date()

                GameMapper.populate(entity: entity, from: game, createdAt: preservedCreatedAt)
                stack.saveContext()
                subject.onNext(())
                observer.onNext(true)
                observer.onCompleted()
            }
            return Disposables.create()
        }
    }

    func removeFavorite(gameID: Int) -> Observable<Bool> {
        let stack = self.stack
        let subject = self.favoritesChangedSubject
        return Observable.create { observer in
            let context = stack.viewContext
            context.perform {
                let request = FavoriteGameEntity.fetchRequest()
                request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))

                do {
                    let matches = try context.fetch(request)
                    guard !matches.isEmpty else {
                        observer.onNext(false)
                        observer.onCompleted()
                        return
                    }
                    matches.forEach { context.delete($0) }
                    stack.saveContext()
                    subject.onNext(())
                    observer.onNext(false)
                    observer.onCompleted()
                } catch {
                    observer.onError(error)
                }
            }
            return Disposables.create()
        }
    }

    private static func fetchEntity(by gameID: Int, in context: NSManagedObjectContext) -> FavoriteGameEntity? {
        let request = FavoriteGameEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %lld", Int64(gameID))
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }
}
