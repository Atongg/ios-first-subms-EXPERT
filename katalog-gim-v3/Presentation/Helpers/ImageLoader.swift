import SwiftUI
import UIKit

protocol ImageLoading {
    func loadImage(from url: URL) async -> UIImage?
}

final class PresentationImageLoader: ImageLoading {
    private let imageUseCase: ImageUseCaseProtocol

    init(imageUseCase: ImageUseCaseProtocol) {
        self.imageUseCase = imageUseCase
    }

    func loadImage(from url: URL) async -> UIImage? {
        guard let data = await imageUseCase.loadImageData(from: url) else {
            return nil
        }
        return UIImage(data: data)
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
