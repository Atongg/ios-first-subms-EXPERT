import SwiftUI

struct MainTabView: View {
    let homeViewModel: HomeViewModel
    let favoritesViewModel: FavoritesViewModel
    let aboutViewModel: AboutViewModel
    let imageLoader: ImageLoading
    let makeDetailView: (GameModel) -> GameDetailView

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(viewModel: homeViewModel, makeDetailView: makeDetailView)
            }
            .tabItem {
                Label("Beranda", systemImage: "house")
            }

            NavigationStack {
                FavoritesView(viewModel: favoritesViewModel, makeDetailView: makeDetailView)
            }
            .tabItem {
                Label("Favorit", systemImage: "heart")
            }

            NavigationStack {
                AboutView(viewModel: aboutViewModel)
            }
            .tabItem {
                Label("About", systemImage: "person.circle")
            }
        }
        .environment(\.imageLoader, imageLoader)
    }
}
