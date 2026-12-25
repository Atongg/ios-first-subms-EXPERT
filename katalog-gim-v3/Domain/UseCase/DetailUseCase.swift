import Foundation
import RxSwift

protocol DetailUseCaseProtocol {
    func getGameDetail(id: Int) -> Observable<GameDetailModel>
    func isFavorite(gameID: Int) -> Observable<Bool>
    func toggleFavorite(gameID: Int, game: GameModel?) -> Observable<Bool>
}

nonisolated final class DetailInteractor: DetailUseCaseProtocol {
    private let repository: GameRepositoryProtocol

    init(repository: GameRepositoryProtocol) {
        self.repository = repository
    }

    func getGameDetail(id: Int) -> Observable<GameDetailModel> {
        repository.fetchGameDetail(id: id)
    }

    func isFavorite(gameID: Int) -> Observable<Bool> {
        repository.isFavorite(gameID: gameID)
    }

    func toggleFavorite(gameID: Int, game: GameModel?) -> Observable<Bool> {
        let repository = self.repository
        return repository.isFavorite(gameID: gameID)
            .take(1)
            .flatMap { isCurrentlyFavorite -> Observable<Bool> in
                if isCurrentlyFavorite {
                    return repository.removeFavorite(gameID: gameID)
                }
                guard let game else {
                    return .just(false)
                }
                return repository.addFavorite(game)
            }
    }
}
