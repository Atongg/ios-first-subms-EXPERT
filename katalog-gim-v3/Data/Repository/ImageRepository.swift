import Foundation
import RxSwift

nonisolated final class ImageRepository: ImageRepositoryProtocol {
    private let remoteDataSource: ImageRemoteDataSourceProtocol

    init(remoteDataSource: ImageRemoteDataSourceProtocol) {
        self.remoteDataSource = remoteDataSource
    }

    func fetchImageData(from url: URL) -> Observable<Data?> {
        remoteDataSource.fetchImageData(from: url)
    }
}
