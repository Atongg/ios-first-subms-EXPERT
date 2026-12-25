import Foundation

protocol ImageRepositoryProtocol {
    func fetchImageData(from url: URL) async -> Data?
}
