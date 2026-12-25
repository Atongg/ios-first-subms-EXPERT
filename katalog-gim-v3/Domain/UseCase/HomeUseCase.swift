import Foundation
import RxSwift

protocol HomeUseCaseProtocol {
    func getGames(searchQuery: String?) -> Observable<[GameModel]>
}

nonisolated final class HomeInteractor: HomeUseCaseProtocol {
    private let repository: GameRepositoryProtocol
    private let defaultPageSize = 20

    init(repository: GameRepositoryProtocol) {
        self.repository = repository
    }

    func getGames(searchQuery: String?) -> Observable<[GameModel]> {
        repository.fetchGames(pageSize: defaultPageSize, searchQuery: searchQuery)
    }
}
