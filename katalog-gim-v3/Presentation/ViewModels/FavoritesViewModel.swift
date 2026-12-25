import Combine
import Foundation
import Observation

@Observable
final class FavoritesViewModel {
    private let useCase: FavoritesUseCaseProtocol
    private var cancellable: AnyCancellable?

    var favorites: [GameModel] = []

    init(useCase: FavoritesUseCaseProtocol) {
        self.useCase = useCase
        self.cancellable = useCase.favoritesDidChangePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.loadFavorites()
            }
        loadFavorites()
    }

    func loadFavorites() {
        favorites = useCase.getFavorites()
    }

    func removeFavorite(gameID: Int) {
        useCase.removeFavorite(gameID: gameID)
    }
}
