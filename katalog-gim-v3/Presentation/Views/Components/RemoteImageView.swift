import SwiftUI
import UIKit

struct RemoteImageView: View {
    private enum LoadState {
        case loading
        case loaded(UIImage)
        case failed
    }

    let urlString: String?
    var loadingText: String = "Memuat..."
    var cornerRadius: CGFloat = 10

    @Environment(\.imageLoader) private var imageLoader
    @State private var loadState: LoadState = .loading

    var body: some View {
        Color(.secondarySystemBackground)
            .overlay {
                contentView
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .task(id: urlString) {
                await loadImage()
            }
    }

    @ViewBuilder
    private var contentView: some View {
        switch loadState {
        case .loading:
            ZStack {
                ShimmerView(cornerRadius: 0)
                VStack(spacing: 4) {
                    ProgressView()
                    Text(loadingText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .padding(.horizontal, 4)
                }
            }
        case .loaded(let image):
            GeometryReader { geometry in
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
            }
        case .failed:
            Image(systemName: "gamecontroller.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .foregroundStyle(.tertiary)
        }
    }

    private func loadImage() async {
        guard let urlString, let url = URL(string: urlString), let imageLoader else {
            loadState = .failed
            return
        }

        loadState = .loading
        if let image = await imageLoader.loadImage(from: url) {
            loadState = .loaded(image)
        } else if !Task.isCancelled {
            loadState = .failed
        }
    }
}
