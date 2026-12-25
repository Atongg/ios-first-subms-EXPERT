import Combine
import Foundation

final class GameRepository: GameRepositoryProtocol {
    private let remoteDataSource: RemoteDataSourceProtocol
    private let favoriteLocalDataSource: FavoriteLocalDataSourceProtocol

    var favoritesDidChangePublisher: AnyPublisher<Void, Never> {
        favoriteLocalDataSource.favoritesDidChangePublisher
    }

    init(
        remoteDataSource: RemoteDataSourceProtocol,
        favoriteLocalDataSource: FavoriteLocalDataSourceProtocol
    ) {
        self.remoteDataSource = remoteDataSource
        self.favoriteLocalDataSource = favoriteLocalDataSource
    }

    func fetchGames(pageSize: Int, searchQuery: String?) async throws -> [GameModel] {
        let responses = try await remoteDataSource.fetchGames(
            pageSize: pageSize,
            searchQuery: searchQuery
        )
        return responses.map(GameMapper.mapResponseToDomain)
    }

    func fetchGameDetail(id: Int) async throws -> GameDetailModel {
        let response = try await remoteDataSource.fetchGameDetail(id: id)
        return GameMapper.mapDetailResponseToDomain(response)
    }

    func isFavorite(gameID: Int) -> Bool {
        favoriteLocalDataSource.isFavorite(gameID: gameID)
    }

    func fetchFavorites() -> [GameModel] {
        favoriteLocalDataSource.fetchFavoriteEntities().map(GameMapper.mapEntityToDomain)
    }

    func addFavorite(_ game: GameModel) {
        favoriteLocalDataSource.addFavorite(game)
    }

    func removeFavorite(gameID: Int) {
        favoriteLocalDataSource.removeFavorite(gameID: gameID)
    }
}
