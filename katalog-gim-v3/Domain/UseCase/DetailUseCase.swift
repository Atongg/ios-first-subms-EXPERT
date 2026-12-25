import Foundation

protocol DetailUseCaseProtocol {
    func getGameDetail(id: Int) async throws -> GameDetailModel
    func isFavorite(gameID: Int) -> Bool
    func toggleFavorite(gameID: Int, game: GameModel?) -> Bool
}

final class DetailInteractor: DetailUseCaseProtocol {
    private let repository: GameRepositoryProtocol

    init(repository: GameRepositoryProtocol) {
        self.repository = repository
    }

    func getGameDetail(id: Int) async throws -> GameDetailModel {
        try await repository.fetchGameDetail(id: id)
    }

    func isFavorite(gameID: Int) -> Bool {
        repository.isFavorite(gameID: gameID)
    }

    func toggleFavorite(gameID: Int, game: GameModel?) -> Bool {
        if repository.isFavorite(gameID: gameID) {
            repository.removeFavorite(gameID: gameID)
            return false
        }

        guard let game else {
            return false
        }

        repository.addFavorite(game)
        return true
    }
}
