import Foundation

final class ImageRepository: ImageRepositoryProtocol {
    private let remoteDataSource: ImageRemoteDataSourceProtocol

    init(remoteDataSource: ImageRemoteDataSourceProtocol) {
        self.remoteDataSource = remoteDataSource
    }

    func fetchImageData(from url: URL) async -> Data? {
        await remoteDataSource.fetchImageData(from: url)
    }
}
