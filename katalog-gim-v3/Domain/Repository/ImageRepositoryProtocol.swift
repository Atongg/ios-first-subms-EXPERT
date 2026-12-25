import Foundation
import RxSwift

protocol ImageRepositoryProtocol {
    func fetchImageData(from url: URL) -> Observable<Data?>
}
