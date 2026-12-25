import Foundation

protocol ProfileUseCaseProtocol {
    func getProfile() -> UserProfileModel
    func saveProfile(_ profile: UserProfileModel)
    func resetProfile() -> UserProfileModel
}

final class ProfileInteractor: ProfileUseCaseProtocol {
    private let repository: ProfileRepositoryProtocol

    init(repository: ProfileRepositoryProtocol) {
        self.repository = repository
    }

    func getProfile() -> UserProfileModel {
        repository.loadProfile()
    }

    func saveProfile(_ profile: UserProfileModel) {
        repository.saveProfile(profile)
    }

    func resetProfile() -> UserProfileModel {
        repository.resetProfile()
        return repository.loadProfile()
    }
}
