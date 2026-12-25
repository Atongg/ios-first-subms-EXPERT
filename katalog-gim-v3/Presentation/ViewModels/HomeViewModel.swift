import Foundation
import Observation

@Observable
final class HomeViewModel {
    enum ViewState: Equatable {
        case loading(message: String)
        case loaded([GameModel])
        case empty(message: String)
        case error(message: String)
    }

    private let useCase: HomeUseCaseProtocol

    var viewState: ViewState = .loading(message: "Sedang memuat list item...")
    var searchText = ""

    private var games: [GameModel] = []
    private var currentSearchQuery = ""
    private var searchDebounceTask: Task<Void, Never>?

    init(useCase: HomeUseCaseProtocol) {
        self.useCase = useCase
    }

    func loadInitialIfNeeded() async {
        guard games.isEmpty else { return }
        await loadGames(query: nil)
    }

    func submitSearch() async {
        searchDebounceTask?.cancel()
        await loadGames(query: searchText)
    }

    func handleSearchTextChange(_ newValue: String) {
        let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
        searchDebounceTask?.cancel()
        guard trimmed != currentSearchQuery else { return }

        searchDebounceTask = Task {
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            await loadGames(query: trimmed)
        }
    }

    func refresh() async {
        await loadGames(query: currentSearchQuery, showShimmer: games.isEmpty)
    }

    func retry() async {
        await loadGames(query: currentSearchQuery)
    }

    private func loadGames(query: String?, showShimmer: Bool = true) async {
        let trimmedQuery = query?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        currentSearchQuery = trimmedQuery

        if showShimmer {
            let loadingMessage = trimmedQuery.isEmpty
                ? "Sedang memuat list item..."
                : "Mencari item \"\(trimmedQuery)\"..."
            viewState = .loading(message: loadingMessage)
        }

        do {
            let fetchedGames = try await useCase.getGames(
                searchQuery: trimmedQuery.isEmpty ? nil : trimmedQuery
            )
            guard currentSearchQuery == trimmedQuery else { return }

            games = fetchedGames
            if fetchedGames.isEmpty {
                let emptyMessage = trimmedQuery.isEmpty
                    ? "Belum ada data item yang tersedia."
                    : "Tidak ditemukan item dengan kata kunci \"\(trimmedQuery)\"."
                viewState = .empty(message: emptyMessage)
            } else {
                viewState = .loaded(fetchedGames)
            }
        } catch {
            guard currentSearchQuery == trimmedQuery else { return }
            games = []
            viewState = .error(message: error.localizedDescription)
        }
    }
}
