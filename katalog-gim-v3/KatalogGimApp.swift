import SwiftUI

@main
struct KatalogGimApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                NavigationStack {
                    HomeView()
                }
                .tabItem {
                    Label("Beranda", systemImage: "house")
                }

                NavigationStack {
                    FavoritesView()
                }
                .tabItem {
                    Label("Favorit", systemImage: "heart")
                }

                NavigationStack {
                    AboutView()
                }
                .tabItem {
                    Label("About", systemImage: "person.circle")
                }
            }
        }
    }
}
