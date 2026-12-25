import SwiftUI

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel
    let makeDetailView: (GameModel) -> GameDetailView

    var body: some View {
        ZStack(alignment: .top) {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            contentView
        }
        .navigationTitle("Beranda")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $viewModel.searchText, prompt: "Cari Item")
        .onSubmit(of: .search) {
            Task {
                await viewModel.submitSearch()
            }
        }
        .onChange(of: viewModel.searchText) { _, newValue in
            viewModel.handleSearchTextChange(newValue)
        }
        .navigationDestination(for: GameModel.self) { game in
            makeDetailView(game)
        }
        .task {
            await viewModel.loadInitialIfNeeded()
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch viewModel.viewState {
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
                await viewModel.refresh()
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
                        await viewModel.retry()
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
