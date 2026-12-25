import Cleanse
import Foundation

nonisolated struct GameDetailViewModelFactoryTag: AssistedFactory {
    typealias Element = GameDetailViewModel
    typealias Seed = GameDetailSeed
}

nonisolated struct PresentationModule: Cleanse.Module {
    static func configure(binder: Binder<Unscoped>) {
        binder.bind(HomeViewModel.self)
            .to { (useCase: HomeUseCaseProtocol) in
                MainActor.assumeIsolated {
                    HomeViewModel(useCase: useCase)
                }
            }

        binder.bind(FavoritesViewModel.self)
            .to { (useCase: FavoritesUseCaseProtocol) in
                MainActor.assumeIsolated {
                    FavoritesViewModel(useCase: useCase)
                }
            }

        binder.bind(AboutViewModel.self)
            .to { (useCase: ProfileUseCaseProtocol) in
                MainActor.assumeIsolated {
                    AboutViewModel(useCase: useCase)
                }
            }

        binder.bind(ImageLoading.self)
            .to { (useCase: ImageUseCaseProtocol) in
                MainActor.assumeIsolated {
                    PresentationImageLoader(imageUseCase: useCase)
                }
            }

        binder.bindFactory(GameDetailViewModel.self)
            .with(GameDetailViewModelFactoryTag.self)
            .to { (seed: Assisted<GameDetailSeed>, useCase: DetailUseCaseProtocol) in
                let params = seed.get()
                return MainActor.assumeIsolated {
                    GameDetailViewModel(
                        gameID: params.gameID,
                        initialTitle: params.initialTitle,
                        previewImageURL: params.previewImageURL,
                        initialGame: params.initialGame,
                        useCase: useCase
                    )
                }
            }
    }
}
