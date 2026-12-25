import Alamofire
import Foundation
@preconcurrency import RxSwift

protocol ImageRemoteDataSourceProtocol {
    func fetchImageData(from url: URL) -> Observable<Data?>
}

nonisolated private final class ImageDataCache: @unchecked Sendable {
    private let cache = NSCache<NSURL, NSData>()

    init(countLimit: Int = 150) {
        cache.countLimit = countLimit
    }

    func data(for url: URL) -> Data? {
        cache.object(forKey: url as NSURL) as Data?
    }

    func setData(_ data: Data, for url: URL) {
        cache.setObject(data as NSData, forKey: url as NSURL)
    }
}

nonisolated final class AlamofireImageRemoteDataSource: ImageRemoteDataSourceProtocol {
    private let cache = ImageDataCache()
    private let session: Session

    init(session: Session) {
        self.session = session
    }

    func fetchImageData(from url: URL) -> Observable<Data?> {
        if let cached = cache.data(for: url) {
            return .just(cached)
        }

        let cache = self.cache
        let session = self.session

        return Observable.create { observer in
            let dataRequest = session.request(url)
                .validate(statusCode: 200..<300)
                .responseData { response in
                    switch response.result {
                    case .success(let data) where !data.isEmpty:
                        cache.setData(data, for: url)
                        observer.onNext(data)
                        observer.onCompleted()
                    default:
                        observer.onNext(nil)
                        observer.onCompleted()
                    }
                }

            return Disposables.create {
                dataRequest.cancel()
            }
        }
    }
}
