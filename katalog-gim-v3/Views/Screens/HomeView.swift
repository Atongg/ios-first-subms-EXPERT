import SwiftUI

struct HomeView: View {
    private enum ViewState {
        case loading(message: String)
        case loaded([Game])
        case empty(message: String)
        case error(message: String)
    }

    @State private var viewState: ViewState = .loading(message: "Sedang memuat list item...")
    @State private var games: [Game] = []
    @State private var searchText = ""
    @State private var currentSearchQuery = ""
    @State private var searchDebounceTask: Task<Void, Never>?

    var body: some View {
        ZStack(alignment: .top) {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            contentView
        }
        .navigationTitle("Beranda")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, prompt: "Cari Item")
        .onSubmit(of: .search) {
            searchDebounceTask?.cancel()
            Task {
                await loadGames(query: searchText)
            }
        }
        .onChange(of: searchText) { _, newValue in
            handleSearchTextChange(newValue)
        }
        .navigationDestination(for: Game.self) { game in
            GameDetailView(
                gameID: game.id,
                initialTitle: game.name,
                previewImageURL: game.backgroundImage,
                initialGame: game
            )
        }
        .task {
            if games.isEmpty {
                await loadGames(query: nil)
            }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch viewState {
        case .loading(let message):
            VStack(spacing: 0) {
                loadingBanner(message: message)
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(0..<6, id: \.self) { _ in
                            ShimmerGameRowView()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
            }

        case .loaded(let items):
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(items) { game in
                        NavigationLink(value: game) {
                            GameRowView(game: game)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .refreshable {
                await loadGames(query: currentSearchQuery, showShimmer: games.isEmpty)
            }

        case .empty(let message):
            statusView(
                systemImage: "magnifyingglass",
                message: message,
                showRetry: false
            )

        case .error(let message):
            statusView(
                systemImage: "exclamationmark.triangle",
                message: message,
                showRetry: true
            )
        }
    }

    private func loadingBanner(message: String) -> some View {
        HStack(spacing: 8) {
            ProgressView()
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private func statusView(
        systemImage: String,
        message: String,
        showRetry: Bool
    ) -> some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .foregroundStyle(.secondary)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if showRetry {
                Button("Coba Lagi") {
                    Task {
                        await loadGames(query: currentSearchQuery)
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func handleSearchTextChange(_ newValue: String) {
        let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
        searchDebounceTask?.cancel()
        guard trimmed != currentSearchQuery else { return }

        searchDebounceTask = Task {
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            await loadGames(query: trimmed)
        }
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
            let fetchedGames = try await RAWGService.shared.fetchGames(
                pageSize: APIConfig.defaultPageSize,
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
