import SwiftUI
import UIKit

struct ProfileAvatarView: View {
    let customAvatarData: Data?
    var size: CGFloat = 120
    var borderWidth: CGFloat = 3

    private let defaultPhotoAssetName = "myphoto"

    var body: some View {
        avatarContent
            .background(Color(.tertiarySystemFill))
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(Color.accentColor, lineWidth: borderWidth)
            )
    }

    @ViewBuilder
    private var avatarContent: some View {
        if let image = resolvedImage {
            let alignment: Alignment = image.size.height >= image.size.width ? .top : .center

            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size, alignment: alignment)
        } else {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(Color.accentColor)
        }
    }

    private var resolvedImage: UIImage? {
        if let customAvatarData,
           let customImage = UIImage(data: customAvatarData),
           customImage.size.width > 0,
           customImage.size.height > 0 {
            return customImage
        }

        if let assetImage = UIImage(named: defaultPhotoAssetName),
           assetImage.size.width > 0,
           assetImage.size.height > 0 {
            return assetImage
        }

        return nil
    }
}
