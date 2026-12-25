import Combine
import Foundation

protocol GameRepositoryProtocol {
    var favoritesDidChangePublisher: AnyPublisher<Void, Never> { get }

    func fetchGames(pageSize: Int, searchQuery: String?) async throws -> [GameModel]
    func fetchGameDetail(id: Int) async throws -> GameDetailModel
    func isFavorite(gameID: Int) -> Bool
    func fetchFavorites() -> [GameModel]
    func addFavorite(_ game: GameModel)
    func removeFavorite(gameID: Int)
}
