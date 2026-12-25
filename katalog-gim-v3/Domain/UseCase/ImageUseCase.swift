import Foundation
import RxSwift

protocol ImageUseCaseProtocol {
    func loadImageData(from url: URL) -> Observable<Data?>
}

nonisolated final class ImageInteractor: ImageUseCaseProtocol {
    private let repository: ImageRepositoryProtocol

    init(repository: ImageRepositoryProtocol) {
        self.repository = repository
    }

    func loadImageData(from url: URL) -> Observable<Data?> {
        repository.fetchImageData(from: url)
    }
}
