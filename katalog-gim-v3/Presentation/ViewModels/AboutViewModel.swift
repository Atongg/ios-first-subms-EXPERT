import Foundation
import Observation
import RxSwift

@Observable
final class AboutViewModel {
    private let useCase: ProfileUseCaseProtocol
    private let disposeBag = DisposeBag()

    var profile: UserProfileModel = .defaultProfile
    var isEditingProfile = false

    init(useCase: ProfileUseCaseProtocol) {
        self.useCase = useCase
        loadProfile()
    }

    func loadProfile() {
        useCase.getProfile()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] loadedProfile in
                self?.profile = loadedProfile
            })
            .disposed(by: disposeBag)
    }

    func saveProfile(_ updatedProfile: UserProfileModel) {
        useCase.saveProfile(updatedProfile)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] savedProfile in
                self?.profile = savedProfile
            })
            .disposed(by: disposeBag)
    }

    func resetProfile() {
        useCase.resetProfile()
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] reset in
                self?.profile = reset
            })
            .disposed(by: disposeBag)
    }
}
