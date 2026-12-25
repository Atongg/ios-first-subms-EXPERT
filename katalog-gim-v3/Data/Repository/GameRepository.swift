import Foundation
import RxSwift

nonisolated final class GameRepository: GameRepositoryProtocol {
    private let remoteDataSource: RemoteDataSourceProtocol
    private let favoriteLocalDataSource: FavoriteLocalDataSourceProtocol

    var favoritesDidChangeObservable: Observable<Void> {
        favoriteLocalDataSource.favoritesDidChangeObservable
    }

    init(
        remoteDataSource: RemoteDataSourceProtocol,
        favoriteLocalDataSource: FavoriteLocalDataSourceProtocol
    ) {
        self.remoteDataSource = remoteDataSource
        self.favoriteLocalDataSource = favoriteLocalDataSource
    }

    func fetchGames(pageSize: Int, searchQuery: String?) -> Observable<[GameModel]> {
        remoteDataSource.fetchGames(pageSize: pageSize, searchQuery: searchQuery)
            .map { responses in
                responses.map(GameMapper.mapResponseToDomain)
            }
    }

    func fetchGameDetail(id: Int) -> Observable<GameDetailModel> {
        remoteDataSource.fetchGameDetail(id: id)
            .map(GameMapper.mapDetailResponseToDomain)
    }

    func isFavorite(gameID: Int) -> Observable<Bool> {
        favoriteLocalDataSource.isFavorite(gameID: gameID)
    }

    func fetchFavorites() -> Observable<[GameModel]> {
        favoriteLocalDataSource.fetchFavoriteEntities()
            .map { entities in
                entities.map(GameMapper.mapEntityToDomain)
            }
    }

    func addFavorite(_ game: GameModel) -> Observable<Bool> {
        favoriteLocalDataSource.addFavorite(game)
    }

    func removeFavorite(gameID: Int) -> Observable<Bool> {
        favoriteLocalDataSource.removeFavorite(gameID: gameID)
    }
}
