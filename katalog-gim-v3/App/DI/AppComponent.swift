import Cleanse
import Foundation

nonisolated struct AppDependencies {
    let homeViewModel: HomeViewModel
    let favoritesViewModel: FavoritesViewModel
    let aboutViewModel: AboutViewModel
    let imageLoader: ImageLoading
    let detailViewModelFactory: Factory<GameDetailViewModelFactoryTag>
}

nonisolated struct AppComponent: Cleanse.RootComponent {
    typealias Root = AppDependencies
    typealias Scope = Singleton

    static func configure(binder: Binder<Singleton>) {
        binder.include(module: DataModule.self)
        binder.include(module: DomainModule.self)
        binder.include(module: PresentationModule.self)
    }

    static func configureRoot(
        binder bind: ReceiptBinder<AppDependencies>
    ) -> BindingReceipt<AppDependencies> {
        bind.to(factory: AppDependencies.init)
    }
}
