import Foundation
import Observation
import RxSwift

@Observable
final class HomeViewModel {
    enum ViewState: Equatable {
        case loading(message: String)
        case loaded([GameModel])
        case empty(message: String)
        case error(message: String)
    }

    private let useCase: HomeUseCaseProtocol
    private let disposeBag = DisposeBag()
    private let searchQuerySubject = PublishSubject<String>()
    private let gamesRequestDisposable = SerialDisposable()

    var viewState: ViewState = .loading(message: "Sedang memuat list item...")
    var searchText = ""

    private var games: [GameModel] = []
    private var currentSearchQuery = ""
    private var hasLoadedInitialData = false

    init(useCase: HomeUseCaseProtocol) {
        self.useCase = useCase
        bindSearch()
    }

    func loadInitialIfNeeded() {
        guard !hasLoadedInitialData else { return }
        fetchGames(query: searchText)
    }

    func submitSearch() {
        fetchGames(query: searchText)
    }

    func handleSearchTextChange(_ newValue: String) {
        searchQuerySubject.onNext(newValue)
    }

    func refresh() async {
        await withCheckedContinuation { continuation in
            var hasResumed = false
            let completeOnce = {
                guard !hasResumed else { return }
                hasResumed = true
                continuation.resume()
            }

            fetchGames(
                query: currentSearchQuery,
                showShimmer: games.isEmpty,
                onFinished: completeOnce
            )
        }
    }

    func retry() {
        fetchGames(query: currentSearchQuery)
    }

    private func bindSearch() {
        searchQuerySubject
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .distinctUntilChanged()
            .debounce(.milliseconds(450), scheduler: MainScheduler.instance)
            .subscribe(onNext: { [weak self] query in
                guard let self, query != self.currentSearchQuery else { return }
                self.fetchGames(query: query)
            })
            .disposed(by: disposeBag)
    }

    private func fetchGames(
        query: String?,
        showShimmer: Bool = true,
        onFinished: (() -> Void)? = nil
    ) {
        let trimmedQuery = query?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        hasLoadedInitialData = true
        currentSearchQuery = trimmedQuery

        if showShimmer {
            let loadingMessage = trimmedQuery.isEmpty
                ? "Sedang memuat list item..."
                : "Mencari item \"\(trimmedQuery)\"..."
            viewState = .loading(message: loadingMessage)
        }

        let queryParam = trimmedQuery.isEmpty ? nil : trimmedQuery
        gamesRequestDisposable.disposable = useCase.getGames(searchQuery: queryParam)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onNext: { [weak self] fetchedGames in
                    guard let self, self.currentSearchQuery == trimmedQuery else { return }
                    self.handleSuccess(fetchedGames, query: trimmedQuery)
                },
                onError: { [weak self] error in
                    guard let self, self.currentSearchQuery == trimmedQuery else { return }
                    self.games = []
                    self.viewState = .error(message: error.localizedDescription)
                    onFinished?()
                },
                onCompleted: {
                    onFinished?()
                },
                onDisposed: {
                    onFinished?()
                }
            )
    }

    private func handleSuccess(_ fetchedGames: [GameModel], query: String) {
        games = fetchedGames
        if fetchedGames.isEmpty {
            let emptyMessage = query.isEmpty
                ? "Belum ada data item yang tersedia."
                : "Tidak ditemukan item dengan kata kunci \"\(query)\"."
            viewState = .empty(message: emptyMessage)
        } else {
            viewState = .loaded(fetchedGames)
        }
    }
}
