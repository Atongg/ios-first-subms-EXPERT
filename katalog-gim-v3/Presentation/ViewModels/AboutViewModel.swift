import Foundation
import Observation

@Observable
final class AboutViewModel {
    private let useCase: ProfileUseCaseProtocol

    var profile: UserProfileModel
    var isEditingProfile = false

    init(useCase: ProfileUseCaseProtocol) {
        self.useCase = useCase
        self.profile = useCase.getProfile()
    }

    func loadProfile() {
        profile = useCase.getProfile()
    }

    func saveProfile(_ updatedProfile: UserProfileModel) {
        useCase.saveProfile(updatedProfile)
        profile = useCase.getProfile()
    }

    func resetProfile() {
        profile = useCase.resetProfile()
    }
}
