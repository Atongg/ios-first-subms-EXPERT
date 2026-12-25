import Foundation

protocol ProfileRepositoryProtocol {
    func loadProfile() -> UserProfileModel
    func saveProfile(_ profile: UserProfileModel)
    func resetProfile()
}
