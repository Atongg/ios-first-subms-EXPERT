import Foundation

nonisolated struct UserProfileModel: Equatable, Sendable {
    var name: String
    var role: String
    var bio: String
    var customAvatarData: Data?

    static let defaultProfile = UserProfileModel(
        name: "Amran",
        role: "iOS Developer",
        bio: "Belajar Fundamental Aplikasi iOS | Submission Aplikasi Bentuk Katalog",
        customAvatarData: nil
    )
}
