import Cleanse
import SwiftUI

@main
struct KatalogGimApp: App {
    private let dependencies: AppDependencies

    init() {
        do {
            let componentFactory = try ComponentFactory.of(AppComponent.self)
            self.dependencies = componentFactory.build(())
        } catch {
            fatalError("Gagal menginisialisasi Cleanse dependency graph: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView(
                homeViewModel: dependencies.homeViewModel,
                favoritesViewModel: dependencies.favoritesViewModel,
                aboutViewModel: dependencies.aboutViewModel,
                imageLoader: dependencies.imageLoader
            ) { game in
                let seed = GameDetailSeed(
                    gameID: game.id,
                    initialTitle: game.name,
                    previewImageURL: game.backgroundImage,
                    initialGame: game
                )
                let viewModel = dependencies.detailViewModelFactory.build(seed)
                return GameDetailView(viewModel: viewModel)
            }
        }
    }
}
