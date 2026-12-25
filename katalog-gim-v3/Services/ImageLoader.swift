import Alamofire
import UIKit

final class ImageLoader {
    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()
    private let session: Session

    init(session: Session = .default) {
        self.session = session
        self.cache.countLimit = 150
    }

    func loadImage(from url: URL) async -> UIImage? {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }

        do {
            let data = try await session.request(url)
                .validate(statusCode: 200..<300)
                .serializingData()
                .value

            guard !Task.isCancelled, let image = UIImage(data: data) else {
                return nil
            }
            cache.setObject(image, forKey: url as NSURL)
            return image
        } catch {
            return nil
        }
    }
}
