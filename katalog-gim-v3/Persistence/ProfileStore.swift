import Foundation

struct UserProfile: Equatable {
    var name: String
    var role: String
    var bio: String
    var customAvatarData: Data?

    static let defaultProfile = UserProfile(
        name: "Amran",
        role: "iOS Developer",
        bio: "Belajar Fundamental Aplikasi iOS | Submission Aplikasi Bentuk Katalog",
        customAvatarData: nil
    )
}

protocol ProfileStoring {
    func loadProfile() -> UserProfile
    func saveProfile(_ profile: UserProfile)
    func resetProfile()
}

final class ProfileStore: ProfileStoring {
    static let shared = ProfileStore()

    private enum Keys {
        static let name = "profile.name"
        static let role = "profile.role"
        static let bio = "profile.bio"
    }

    private let userDefaults: UserDefaults
    private let fileManager: FileManager
    private let avatarFileURL: URL?

    init(
        userDefaults: UserDefaults = .standard,
        fileManager: FileManager = .default,
        avatarFileURL: URL? = nil
    ) {
        self.userDefaults = userDefaults
        self.fileManager = fileManager
        if let avatarFileURL {
            self.avatarFileURL = avatarFileURL
        } else {
            let supportDir = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            self.avatarFileURL = supportDir?.appendingPathComponent("profile_avatar.jpg")
        }
    }

    func loadProfile() -> UserProfile {
        let defaults = UserProfile.defaultProfile
        let savedName = userDefaults.string(forKey: Keys.name)
        let savedRole = userDefaults.string(forKey: Keys.role)
        let savedBio = userDefaults.string(forKey: Keys.bio)

        return UserProfile(
            name: nonEmptyOrDefault(savedName, fallback: defaults.name),
            role: nonEmptyOrDefault(savedRole, fallback: defaults.role),
            bio: savedBio ?? defaults.bio,
            customAvatarData: loadAvatarData()
        )
    }

    func saveProfile(_ profile: UserProfile) {
        let trimmedName = profile.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedRole = profile.role.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBio = profile.bio.trimmingCharacters(in: .whitespacesAndNewlines)
        let defaults = UserProfile.defaultProfile

        userDefaults.set(trimmedName.isEmpty ? defaults.name : trimmedName, forKey: Keys.name)
        userDefaults.set(trimmedRole.isEmpty ? defaults.role : trimmedRole, forKey: Keys.role)
        userDefaults.set(trimmedBio, forKey: Keys.bio)

        saveAvatarData(profile.customAvatarData)
    }

    func resetProfile() {
        userDefaults.removeObject(forKey: Keys.name)
        userDefaults.removeObject(forKey: Keys.role)
        userDefaults.removeObject(forKey: Keys.bio)
        saveAvatarData(nil)
    }

    private func nonEmptyOrDefault(_ value: String?, fallback: String) -> String {
        guard let value else { return fallback }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }

    private func loadAvatarData() -> Data? {
        guard let avatarFileURL, fileManager.fileExists(atPath: avatarFileURL.path) else {
            return nil
        }
        return try? Data(contentsOf: avatarFileURL)
    }

    private func saveAvatarData(_ data: Data?) {
        guard let avatarFileURL else { return }

        guard let data else {
            if fileManager.fileExists(atPath: avatarFileURL.path) {
                try? fileManager.removeItem(at: avatarFileURL)
            }
            return
        }

        let directory = avatarFileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: directory.path) {
            try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        try? data.write(to: avatarFileURL, options: .atomic)
    }
}
