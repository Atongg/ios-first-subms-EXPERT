import Foundation
import Observation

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
        self.isFavorite = useCase.isFavorite(gameID: gameID)
    }

    func refreshFavoriteStatus() {
        isFavorite = useCase.isFavorite(gameID: gameID)
    }

    func toggleFavorite() {
        let game = loadedDetail?.toGameModel() ?? initialGame
        isFavorite = useCase.toggleFavorite(gameID: gameID, game: game)
    }

    func loadDetailIfNeeded() async {
        guard loadedDetail == nil else { return }
        await fetchDetail()
    }

    func fetchDetail() async {
        loadState = .loading
        do {
            let detail = try await useCase.getGameDetail(id: gameID)
            loadedDetail = detail
            loadState = .loaded(detail)
        } catch {
            loadState = .error(error.localizedDescription)
        }
    }
}
