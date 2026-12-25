import SwiftUI

struct FavoritesView: View {
    let viewModel: FavoritesViewModel
    let makeDetailView: (GameModel) -> GameDetailView

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            if viewModel.favorites.isEmpty {
                emptyStateView
            } else {
                favoritesListView
            }
        }
        .navigationTitle("Favorit")
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(for: GameModel.self) { game in
            makeDetailView(game)
        }
        .onAppear {
            viewModel.loadFavorites()
        }
    }

    private var favoritesListView: some View {
        List {
            ForEach(viewModel.favorites) { game in
                ZStack {
                    NavigationLink(value: game) {
                        EmptyView()
                    }
                    .opacity(0)

                    GameRowView(game: game)
                }
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        viewModel.removeFavorite(gameID: game.id)
                    } label: {
                        Label("Hapus", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.top, 8, for: .scrollContent)
        .contentMargins(.bottom, 16, for: .scrollContent)
    }

    private var emptyStateView: some View {
        VStack(spacing: 10) {
            Image(systemName: "heart.slash")
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .foregroundStyle(.secondary)

            Text("Belum Ada Game Favorit")
                .font(.headline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)

            Text("Tambahkan game ke daftar favorit melalui halaman detail dengan menekan ikon hati.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
    }
}
