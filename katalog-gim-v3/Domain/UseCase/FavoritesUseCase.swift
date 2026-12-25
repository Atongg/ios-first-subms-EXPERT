import Foundation
import RxSwift

protocol FavoritesUseCaseProtocol {
    var favoritesDidChangeObservable: Observable<Void> { get }

    func getFavorites() -> Observable<[GameModel]>
    func removeFavorite(gameID: Int) -> Observable<Bool>
}

nonisolated final class FavoritesInteractor: FavoritesUseCaseProtocol {
    private let repository: GameRepositoryProtocol

    var favoritesDidChangeObservable: Observable<Void> {
        repository.favoritesDidChangeObservable
    }

    init(repository: GameRepositoryProtocol) {
        self.repository = repository
    }

    func getFavorites() -> Observable<[GameModel]> {
        repository.fetchFavorites()
    }

    func removeFavorite(gameID: Int) -> Observable<Bool> {
        repository.removeFavorite(gameID: gameID)
    }
}
