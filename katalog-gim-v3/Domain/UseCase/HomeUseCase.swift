import Foundation

protocol HomeUseCaseProtocol {
    func getGames(searchQuery: String?) async throws -> [GameModel]
}

final class HomeInteractor: HomeUseCaseProtocol {
    private let repository: GameRepositoryProtocol
    private let defaultPageSize = 20

    init(repository: GameRepositoryProtocol) {
        self.repository = repository
    }

    func getGames(searchQuery: String?) async throws -> [GameModel] {
        try await repository.fetchGames(pageSize: defaultPageSize, searchQuery: searchQuery)
    }
}
