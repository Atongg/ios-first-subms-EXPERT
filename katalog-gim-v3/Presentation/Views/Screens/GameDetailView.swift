import SwiftUI

struct GameDetailView: View {
    @State private var viewModel: GameDetailViewModel

    init(viewModel: GameDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                RemoteImageView(
                    urlString: viewModel.activeImageURL,
                    loadingText: "Memuat gambar sampul...",
                    cornerRadius: 14
                )
                .frame(height: 220)

                Text(viewModel.activeTitle)
                    .font(.title2)
                    .foregroundStyle(.primary)

                if let detail = viewModel.loadedDetail {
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
        .navigationTitle(viewModel.activeTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                favoriteButton
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.isFavorite)
        .onAppear {
            viewModel.refreshFavoriteStatus()
        }
        .task {
            await viewModel.loadDetailIfNeeded()
        }
    }

    private var favoriteButton: some View {
        Button {
            viewModel.toggleFavorite()
        } label: {
            Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(viewModel.isFavorite ? .red : .primary)
        }
        .accessibilityLabel(viewModel.isFavorite ? "Hapus dari Favorit" : "Tambah ke Favorit")
        .disabled(!viewModel.canToggleFavorite)
    }

    @ViewBuilder
    private var detailStateView: some View {
        switch viewModel.loadState {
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
                    await viewModel.fetchDetail()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private func infoCard(for detail: GameDetailModel) -> some View {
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

    private func descriptionSection(for detail: GameDetailModel) -> some View {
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

    private func ratingSummaryText(for detail: GameDetailModel) -> String {
        var text = String(format: "★ %.2f / 5.0", detail.rating)
        if let count = detail.ratingsCount {
            text += " (\(count) ulasan)"
        }
        if let metacritic = detail.metacritic {
            text += "  •  Metacritic: \(metacritic)"
        }
        return text
    }

    private func infoRows(for detail: GameDetailModel) -> [(title: String, value: String)] {
        var rows: [(title: String, value: String)] = [
            ("Tanggal Rilis", DateFormatterHelper.formatReleaseDate(detail.released))
        ]

        if let playtime = detail.playtime, playtime > 0 {
            rows.append(("Estimasi Bermain", "\(playtime) jam"))
        }

        let genres = detail.genres.map(\.name).joined(separator: ", ")
        if !genres.isEmpty {
            rows.append(("Genre", genres))
        }

        let platforms = detail.platforms.map(\.name).joined(separator: ", ")
        if !platforms.isEmpty {
            rows.append(("Platform", platforms))
        }

        let developers = detail.developers.map(\.name).joined(separator: ", ")
        if !developers.isEmpty {
            rows.append(("Developer", developers))
        }

        let publishers = detail.publishers.map(\.name).joined(separator: ", ")
        if !publishers.isEmpty {
            rows.append(("Publisher", publishers))
        }

        if let website = detail.website, !website.isEmpty {
            rows.append(("Website", website))
        }

        return rows
    }
}
