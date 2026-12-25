import Foundation
import RxSwift

protocol ProfileRepositoryProtocol {
    func loadProfile() -> Observable<UserProfileModel>
    func saveProfile(_ profile: UserProfileModel) -> Observable<UserProfileModel>
    func resetProfile() -> Observable<UserProfileModel>
}
