import Foundation
import RxSwift

protocol ProfileLocalDataSourceProtocol {
    func loadProfile() -> Observable<UserProfileModel>
    func saveProfile(_ profile: UserProfileModel) -> Observable<UserProfileModel>
    func resetProfile() -> Observable<UserProfileModel>
}

nonisolated final class UserDefaultsProfileLocalDataSource: ProfileLocalDataSourceProtocol {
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

    func loadProfile() -> Observable<UserProfileModel> {
        Observable.create { [weak self] observer in
            guard let self else {
                observer.onCompleted()
                return Disposables.create()
            }

            do {
                observer.onNext(try self.readProfile())
                observer.onCompleted()
            } catch {
                observer.onError(Self.mapStorageError(error))
            }
            return Disposables.create()
        }
    }

    func saveProfile(_ profile: UserProfileModel) -> Observable<UserProfileModel> {
        Observable.create { [weak self] observer in
            guard let self else {
                observer.onCompleted()
                return Disposables.create()
            }

            do {
                try self.saveAvatarData(profile.customAvatarData)

                let trimmedName = profile.name.trimmingCharacters(in: .whitespacesAndNewlines)
                let trimmedRole = profile.role.trimmingCharacters(in: .whitespacesAndNewlines)
                let trimmedBio = profile.bio.trimmingCharacters(in: .whitespacesAndNewlines)
                let defaults = UserProfileModel.defaultProfile

                self.userDefaults.set(trimmedName.isEmpty ? defaults.name : trimmedName, forKey: Keys.name)
                self.userDefaults.set(trimmedRole.isEmpty ? defaults.role : trimmedRole, forKey: Keys.role)
                self.userDefaults.set(trimmedBio, forKey: Keys.bio)

                observer.onNext(try self.readProfile())
                observer.onCompleted()
            } catch {
                observer.onError(Self.mapStorageError(error))
            }
            return Disposables.create()
        }
    }

    func resetProfile() -> Observable<UserProfileModel> {
        Observable.create { [weak self] observer in
            guard let self else {
                observer.onCompleted()
                return Disposables.create()
            }

            do {
                try self.saveAvatarData(nil)
                self.userDefaults.removeObject(forKey: Keys.name)
                self.userDefaults.removeObject(forKey: Keys.role)
                self.userDefaults.removeObject(forKey: Keys.bio)

                observer.onNext(try self.readProfile())
                observer.onCompleted()
            } catch {
                observer.onError(Self.mapStorageError(error))
            }
            return Disposables.create()
        }
    }

    private func readProfile() throws -> UserProfileModel {
        let defaults = UserProfileModel.defaultProfile
        let savedName = userDefaults.string(forKey: Keys.name)
        let savedRole = userDefaults.string(forKey: Keys.role)
        let savedBio = userDefaults.string(forKey: Keys.bio)

        return UserProfileModel(
            name: nonEmptyOrDefault(savedName, fallback: defaults.name),
            role: nonEmptyOrDefault(savedRole, fallback: defaults.role),
            bio: savedBio ?? defaults.bio,
            customAvatarData: try loadAvatarData()
        )
    }

    private func nonEmptyOrDefault(_ value: String?, fallback: String) -> String {
        guard let value else { return fallback }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }

    private func loadAvatarData() throws -> Data? {
        guard let avatarFileURL, fileManager.fileExists(atPath: avatarFileURL.path) else {
            return nil
        }
        return try Data(contentsOf: avatarFileURL)
    }

    private func saveAvatarData(_ data: Data?) throws {
        guard let avatarFileURL else {
            if data != nil {
                throw DomainError.storageFailed("Lokasi penyimpanan foto profil tidak tersedia.")
            }
            return
        }

        guard let data else {
            if fileManager.fileExists(atPath: avatarFileURL.path) {
                try fileManager.removeItem(at: avatarFileURL)
            }
            return
        }

        let directory = avatarFileURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: directory.path) {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        try data.write(to: avatarFileURL, options: .atomic)
    }

    private static func mapStorageError(_ error: Error) -> DomainError {
        if let domainError = error as? DomainError {
            return domainError
        }
        return .storageFailed(error.localizedDescription)
    }
}
