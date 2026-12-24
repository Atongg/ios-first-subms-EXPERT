import SwiftUI

struct GameDetailView: View {
    private enum LoadState {
        case loading
        case loaded(GameDetail)
        case error(String)
    }

    let gameID: Int
    let initialTitle: String
    let previewImageURL: String?
    let initialGame: Game?
    private let favoriteStore: FavoriteStoring

    @State private var loadState: LoadState = .loading
    @State private var loadedDetail: GameDetail?
    @State private var isFavorite = false

    init(
        gameID: Int,
        initialTitle: String,
        previewImageURL: String?,
        initialGame: Game? = nil,
        favoriteStore: FavoriteStoring = FavoriteStore.shared
    ) {
        self.gameID = gameID
        self.initialTitle = initialTitle
        self.previewImageURL = previewImageURL
        self.initialGame = initialGame
        self.favoriteStore = favoriteStore
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                RemoteImageView(
                    urlString: activeImageURL,
                    loadingText: "Memuat gambar sampul...",
                    cornerRadius: 14
                )
                .frame(height: 220)

                Text(activeTitle)
                    .font(.title2)
                    .foregroundStyle(.primary)

                if let detail = loadedDetail {
                    Text(ratingSummaryText(for: detail))
                        .font(.subheadline)
                        .foregroundStyle(.orange)
                }

                detailStateView
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle(activeTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                favoriteButton
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: isFavorite)
        .onAppear {
            checkFavoriteStatus()
        }
        .task {
            if loadedDetail == nil {
                await fetchDetail()
            }
        }
    }

    private var activeTitle: String {
        loadedDetail?.name ?? initialTitle
    }

    private var activeImageURL: String? {
        loadedDetail?.backgroundImage ?? previewImageURL
    }

    private var favoriteButton: some View {
        Button(action: toggleFavorite) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(isFavorite ? .red : .primary)
        }
        .accessibilityLabel(isFavorite ? "Hapus dari Favorit" : "Tambah ke Favorit")
        .disabled(loadedDetail == nil && initialGame == nil)
    }

    @ViewBuilder
    private var detailStateView: some View {
        switch loadState {
        case .loading:
            loadingCard
        case .error(let message):
            errorView(message: message)
        case .loaded(let detail):
            infoCard(for: detail)
            descriptionSection(for: detail)
        }
    }

    private var loadingCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ProgressView()
                Text("Sedang memuat detail item...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            ShimmerView(cornerRadius: 8)
                .frame(height: 18)
            ShimmerView(cornerRadius: 8)
                .frame(height: 18)
            ShimmerView(cornerRadius: 8)
                .frame(height: 72)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 12) {
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Coba Lagi") {
                Task {
                    await fetchDetail()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private func infoCard(for detail: GameDetail) -> some View {
        let rows = infoRows(for: detail)

        return VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                VStack(alignment: .leading, spacing: 2) {
                    Text(row.title)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Text(row.value)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func descriptionSection(for detail: GameDetail) -> some View {
        let rawDescription = detail.descriptionRaw?.trimmingCharacters(in: .whitespacesAndNewlines)
        let descriptionText = (rawDescription?.isEmpty == false)
            ? rawDescription ?? ""
            : "Deskripsi tidak tersedia untuk item ini."

        return VStack(alignment: .leading, spacing: 8) {
            Text("Deskripsi")
                .font(.headline)
                .foregroundStyle(.primary)

            Text(descriptionText)
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    private func ratingSummaryText(for detail: GameDetail) -> String {
        var text = String(format: "★ %.2f / 5.0", detail.rating)
        if let count = detail.ratingsCount {
            text += " (\(count) ulasan)"
        }
        if let metacritic = detail.metacritic {
            text += "  •  Metacritic: \(metacritic)"
        }
        return text
    }

    private func infoRows(for detail: GameDetail) -> [(title: String, value: String)] {
        var rows: [(title: String, value: String)] = [
            ("Tanggal Rilis", DateFormatterHelper.formatReleaseDate(detail.released))
        ]

        if let playtime = detail.playtime, playtime > 0 {
            rows.append(("Estimasi Bermain", "\(playtime) jam"))
        }
        if let genres = detail.genres?.map(\.name).joined(separator: ", "), !genres.isEmpty {
            rows.append(("Genre", genres))
        }
        if let platforms = detail.platforms?.map(\.platform.name).joined(separator: ", "), !platforms.isEmpty {
            rows.append(("Platform", platforms))
        }
        if let developers = detail.developers?.map(\.name).joined(separator: ", "), !developers.isEmpty {
            rows.append(("Developer", developers))
        }
        if let publishers = detail.publishers?.map(\.name).joined(separator: ", "), !publishers.isEmpty {
            rows.append(("Publisher", publishers))
        }
        if let website = detail.website, !website.isEmpty {
            rows.append(("Website", website))
        }

        return rows
    }

    private func checkFavoriteStatus() {
        isFavorite = favoriteStore.isFavorite(gameID: gameID)
    }

    private func toggleFavorite() {
        if isFavorite {
            favoriteStore.removeFavorite(gameID: gameID)
            isFavorite = false
        } else {
            let gameToSave: Game?
            if let detail = loadedDetail {
                gameToSave = Game(detail: detail)
            } else {
                gameToSave = initialGame
            }
            guard let gameToSave else { return }
            favoriteStore.addFavorite(gameToSave)
            isFavorite = true
        }
    }

    private func fetchDetail() async {
        loadState = .loading
        do {
            let detail = try await RAWGService.shared.fetchGameDetail(id: gameID)
            loadedDetail = detail
            loadState = .loaded(detail)
        } catch {
            loadState = .error(error.localizedDescription)
        }
    }
}
