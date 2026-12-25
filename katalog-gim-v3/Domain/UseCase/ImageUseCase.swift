import Foundation

protocol ImageUseCaseProtocol {
    func loadImageData(from url: URL) async -> Data?
}

final class ImageInteractor: ImageUseCaseProtocol {
    private let repository: ImageRepositoryProtocol

    init(repository: ImageRepositoryProtocol) {
        self.repository = repository
    }

    func loadImageData(from url: URL) async -> Data? {
        await repository.fetchImageData(from: url)
    }
}
