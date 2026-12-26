import Alamofire
import Cleanse
import Foundation

nonisolated struct DataModule: Cleanse.Module {
    typealias Scope = Singleton

    static func configure(binder: Binder<Singleton>) {
        configureCoreDependencies(binder: binder)
        configureDataSources(binder: binder)
        configureRepositories(binder: binder)
    }

    private static func configureCoreDependencies(binder: Binder<Singleton>) {
        binder.bind(Session.self)
            .sharedInScope()
            .to(value: Session.default)

        binder.bind(CoreDataStack.self)
            .sharedInScope()
            .to {
                MainActor.assumeIsolated { CoreDataStack() }
            }

        binder.bind(UserDefaults.self)
            .to(value: UserDefaults.standard)

        binder.bind(FileManager.self)
            .to(value: FileManager.default)

        binder.bind(ImageDataCaching.self)
            .sharedInScope()
            .to {
                MainActor.assumeIsolated { ImageDataCache() }
            }
    }

    private static func configureDataSources(binder: Binder<Singleton>) {
        binder.bind(RemoteDataSourceProtocol.self)
            .sharedInScope()
            .to { (session: Session) in
                MainActor.assumeIsolated { RAWGRemoteDataSource(session: session) }
            }

        binder.bind(ImageRemoteDataSourceProtocol.self)
            .sharedInScope()
            .to { (session: Session, cache: ImageDataCaching) in
                MainActor.assumeIsolated {
                    AlamofireImageRemoteDataSource(session: session, cache: cache)
                }
            }

        binder.bind(FavoriteLocalDataSourceProtocol.self)
            .sharedInScope()
            .to { (stack: CoreDataStack) in
                MainActor.assumeIsolated { CoreDataFavoriteLocalDataSource(stack: stack) }
            }

        binder.bind(ProfileLocalDataSourceProtocol.self)
            .sharedInScope()
            .to { (userDefaults: UserDefaults, fileManager: FileManager) in
                MainActor.assumeIsolated {
                    UserDefaultsProfileLocalDataSource(
                        userDefaults: userDefaults,
                        fileManager: fileManager
                    )
                }
            }
    }

    private static func configureRepositories(binder: Binder<Singleton>) {
        binder.bind(GameRepositoryProtocol.self)
            .sharedInScope()
            .to { (remote: RemoteDataSourceProtocol, local: FavoriteLocalDataSourceProtocol) in
                MainActor.assumeIsolated {
                    GameRepository(remoteDataSource: remote, favoriteLocalDataSource: local)
                }
            }

        binder.bind(ProfileRepositoryProtocol.self)
            .sharedInScope()
            .to { (localDataSource: ProfileLocalDataSourceProtocol) in
                MainActor.assumeIsolated { ProfileRepository(localDataSource: localDataSource) }
            }

        binder.bind(ImageRepositoryProtocol.self)
            .sharedInScope()
            .to { (remoteDataSource: ImageRemoteDataSourceProtocol) in
                MainActor.assumeIsolated { ImageRepository(remoteDataSource: remoteDataSource) }
            }
    }
}
