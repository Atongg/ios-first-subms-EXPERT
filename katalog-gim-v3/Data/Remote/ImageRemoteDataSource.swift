import Alamofire
import Foundation

protocol ImageRemoteDataSourceProtocol {
    func fetchImageData(from url: URL) async -> Data?
}

final class AlamofireImageRemoteDataSource: ImageRemoteDataSourceProtocol {
    private let cache = NSCache<NSURL, NSData>()
    private let session: Session

    init(session: Session) {
        self.session = session
        self.cache.countLimit = 150
    }

    func fetchImageData(from url: URL) async -> Data? {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached as Data
        }

        do {
            let data = try await session.request(url)
                .validate(statusCode: 200..<300)
                .serializingData()
                .value

            guard !Task.isCancelled, !data.isEmpty else {
                return nil
            }
            cache.setObject(data as NSData, forKey: url as NSURL)
            return data
        } catch {
            return nil
        }
    }
}
