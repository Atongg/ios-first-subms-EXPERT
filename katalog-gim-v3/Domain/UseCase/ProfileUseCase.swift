import Foundation
import RxSwift

protocol ProfileUseCaseProtocol {
    func getProfile() -> Observable<UserProfileModel>
    func saveProfile(_ profile: UserProfileModel) -> Observable<UserProfileModel>
    func resetProfile() -> Observable<UserProfileModel>
}

nonisolated final class ProfileInteractor: ProfileUseCaseProtocol {
    private let repository: ProfileRepositoryProtocol

    init(repository: ProfileRepositoryProtocol) {
        self.repository = repository
    }

    func getProfile() -> Observable<UserProfileModel> {
        repository.loadProfile()
    }

    func saveProfile(_ profile: UserProfileModel) -> Observable<UserProfileModel> {
        repository.saveProfile(profile)
    }

    func resetProfile() -> Observable<UserProfileModel> {
        repository.resetProfile()
    }
}
