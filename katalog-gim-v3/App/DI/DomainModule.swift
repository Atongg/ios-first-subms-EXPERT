import Cleanse
import Foundation

nonisolated struct DomainModule: Cleanse.Module {
    static func configure(binder: Binder<Unscoped>) {
        binder.bind(HomeUseCaseProtocol.self)
            .to { (repository: GameRepositoryProtocol) in
                MainActor.assumeIsolated { HomeInteractor(repository: repository) }
            }

        binder.bind(DetailUseCaseProtocol.self)
            .to { (repository: GameRepositoryProtocol) in
                MainActor.assumeIsolated { DetailInteractor(repository: repository) }
            }

        binder.bind(FavoritesUseCaseProtocol.self)
            .to { (repository: GameRepositoryProtocol) in
                MainActor.assumeIsolated { FavoritesInteractor(repository: repository) }
            }

        binder.bind(ProfileUseCaseProtocol.self)
            .to { (repository: ProfileRepositoryProtocol) in
                MainActor.assumeIsolated { ProfileInteractor(repository: repository) }
            }

        binder.bind(ImageUseCaseProtocol.self)
            .to { (repository: ImageRepositoryProtocol) in
                MainActor.assumeIsolated { ImageInteractor(repository: repository) }
            }
    }
}
