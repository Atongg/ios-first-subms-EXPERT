import Foundation
import RxSwift

nonisolated final class ProfileRepository: ProfileRepositoryProtocol {
    private let localDataSource: ProfileLocalDataSourceProtocol

    init(localDataSource: ProfileLocalDataSourceProtocol) {
        self.localDataSource = localDataSource
    }

    func loadProfile() -> Observable<UserProfileModel> {
        localDataSource.loadProfile()
    }

    func saveProfile(_ profile: UserProfileModel) -> Observable<UserProfileModel> {
        localDataSource.saveProfile(profile)
    }

    func resetProfile() -> Observable<UserProfileModel> {
        localDataSource.resetProfile()
    }
}
