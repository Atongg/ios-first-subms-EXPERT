import Foundation
import RxSwift

protocol GameRepositoryProtocol {
    var favoritesDidChangeObservable: Observable<Void> { get }

    func fetchGames(pageSize: Int, searchQuery: String?) -> Observable<[GameModel]>
    func fetchGameDetail(id: Int) -> Observable<GameDetailModel>
    func isFavorite(gameID: Int) -> Observable<Bool>
    func fetchFavorites() -> Observable<[GameModel]>
    func addFavorite(_ game: GameModel) -> Observable<Bool>
    func removeFavorite(gameID: Int) -> Observable<Bool>
}
