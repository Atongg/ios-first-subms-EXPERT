import Foundation
import Observation
import RxSwift

nonisolated struct GameDetailSeed {
    let gameID: Int
    let initialTitle: String
    let previewImageURL: String?
    let initialGame: GameModel?
}

@Observable
final class GameDetailViewModel {
    enum LoadState: Equatable {
        case loading
        case loaded(GameDetailModel)
        case error(String)
    }

    private let gameID: Int
    private let initialTitle: String
    private let previewImageURL: String?
    private let initialGame: GameModel?
    private let useCase: DetailUseCaseProtocol
    private let disposeBag = DisposeBag()
    private let detailDisposable = SerialDisposable()

    var loadState: LoadState = .loading
    var loadedDetail: GameDetailModel?
    var isFavorite = false

    var activeTitle: String {
        loadedDetail?.name ?? initialTitle
    }

    var activeImageURL: String? {
        loadedDetail?.backgroundImage ?? previewImageURL
    }

    var canToggleFavorite: Bool {
        loadedDetail != nil || initialGame != nil
    }

    init(
        gameID: Int,
        initialTitle: String,
        previewImageURL: String?,
        initialGame: GameModel?,
        useCase: DetailUseCaseProtocol
    ) {
        self.gameID = gameID
        self.initialTitle = initialTitle
        self.previewImageURL = previewImageURL
        self.initialGame = initialGame
        self.useCase = useCase
        refreshFavoriteStatus()
    }

    func refreshFavoriteStatus() {
        useCase.isFavorite(gameID: gameID)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] status in
                self?.isFavorite = status
            })
            .disposed(by: disposeBag)
    }

    func toggleFavorite() {
        let game = loadedDetail?.toGameModel() ?? initialGame
        useCase.toggleFavorite(gameID: gameID, game: game)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] updatedStatus in
                self?.isFavorite = updatedStatus
            })
            .disposed(by: disposeBag)
    }

    func loadDetailIfNeeded() {
        guard loadedDetail == nil else { return }
        fetchDetail()
    }

    func fetchDetail() {
        loadState = .loading
        detailDisposable.disposable = useCase.getGameDetail(id: gameID)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onNext: { [weak self] detail in
                    self?.loadedDetail = detail
                    self?.loadState = .loaded(detail)
                },
                onError: { [weak self] error in
                    self?.loadState = .error(error.localizedDescription)
                }
            )
    }
}
