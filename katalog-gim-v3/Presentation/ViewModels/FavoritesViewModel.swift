import Foundation
import Observation
import RxSwift

@Observable
final class FavoritesViewModel {
    private let useCase: FavoritesUseCaseProtocol
    private let disposeBag = DisposeBag()
    private let reloadTrigger = PublishSubject<Void>()

    var favorites: [GameModel] = []

    init(useCase: FavoritesUseCaseProtocol) {
        self.useCase = useCase
        bindFavorites()
    }

    func loadFavorites() {
        reloadTrigger.onNext(())
    }

    func removeFavorite(gameID: Int) {
        useCase.removeFavorite(gameID: gameID)
            .observe(on: MainScheduler.instance)
            .subscribe()
            .disposed(by: disposeBag)
    }

    private func bindFavorites() {
        let useCase = self.useCase

        Observable.merge(
            useCase.favoritesDidChangeObservable,
            reloadTrigger.asObservable()
        )
        .startWith(())
        .flatMapLatest { _ in
            useCase.getFavorites()
                .catchAndReturn([])
        }
        .observe(on: MainScheduler.instance)
        .subscribe(onNext: { [weak self] items in
            self?.favorites = items
        })
        .disposed(by: disposeBag)
    }
}
