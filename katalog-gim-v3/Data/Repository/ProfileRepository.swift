import Foundation

final class ProfileRepository: ProfileRepositoryProtocol {
    private let localDataSource: ProfileLocalDataSourceProtocol

    init(localDataSource: ProfileLocalDataSourceProtocol) {
        self.localDataSource = localDataSource
    }

    func loadProfile() -> UserProfileModel {
        localDataSource.loadProfile()
    }

    func saveProfile(_ profile: UserProfileModel) {
        localDataSource.saveProfile(profile)
    }

    func resetProfile() {
        localDataSource.resetProfile()
    }
}
