import RxSwift
import SwiftUI
import UIKit

protocol ImageLoading {
    func loadImage(from url: URL) -> Observable<UIImage?>
}

final class PresentationImageLoader: ImageLoading {
    private let imageUseCase: ImageUseCaseProtocol

    init(imageUseCase: ImageUseCaseProtocol) {
        self.imageUseCase = imageUseCase
    }

    func loadImage(from url: URL) -> Observable<UIImage?> {
        imageUseCase.loadImageData(from: url)
            .map { data in
                data.flatMap(UIImage.init(data:))
            }
    }
}

private struct ImageLoaderKey: EnvironmentKey {
    static let defaultValue: ImageLoading? = nil
}

extension EnvironmentValues {
    var imageLoader: ImageLoading? {
        get { self[ImageLoaderKey.self] }
        set { self[ImageLoaderKey.self] = newValue }
    }
}
