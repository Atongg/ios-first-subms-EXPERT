import Combine
import Foundation

protocol FavoritesUseCaseProtocol {
    var favoritesDidChangePublisher: AnyPublisher<Void, Never> { get }

    func getFavorites() -> [GameModel]
    func removeFavorite(gameID: Int)
}

final class FavoritesInteractor: FavoritesUseCaseProtocol {
    private let repository: GameRepositoryProtocol

    var favoritesDidChangePublisher: AnyPublisher<Void, Never> {
        repository.favoritesDidChangePublisher
    }

    init(repository: GameRepositoryProtocol) {
        self.repository = repository
    }

    func getFavorites() -> [GameModel] {
        repository.fetchFavorites()
    }

    func removeFavorite(gameID: Int) {
        repository.removeFavorite(gameID: gameID)
    }
}
