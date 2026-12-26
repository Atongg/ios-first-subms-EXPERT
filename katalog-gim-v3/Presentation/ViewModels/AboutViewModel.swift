import Foundation
import Observation
import RxSwift

@Observable
final class AboutViewModel {
    private let useCase: ProfileUseCaseProtocol
    private let disposeBag = DisposeBag()

    var profile: UserProfileModel = .defaultProfile
    var isEditingProfile = false
    var isSaving = false
    var errorMessage: String?

    init(useCase: ProfileUseCaseProtocol) {
        self.useCase = useCase
        loadProfile()
    }

    func loadProfile() {
        useCase.getProfile()
            .observe(on: MainScheduler.instance)
            .subscribe(
                onNext: { [weak self] loadedProfile in
                    self?.profile = loadedProfile
                },
                onError: { [weak self] error in
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    func saveProfile(_ updatedProfile: UserProfileModel) {
        isSaving = true
        errorMessage = nil

        useCase.saveProfile(updatedProfile)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onNext: { [weak self] savedProfile in
                    self?.isSaving = false
                    self?.profile = savedProfile
                    self?.isEditingProfile = false
                },
                onError: { [weak self] error in
                    self?.isSaving = false
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    func resetProfile() {
        useCase.resetProfile()
            .observe(on: MainScheduler.instance)
            .subscribe(
                onNext: { [weak self] reset in
                    self?.profile = reset
                },
                onError: { [weak self] error in
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }
}
