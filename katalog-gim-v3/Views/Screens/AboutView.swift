import SwiftUI
import UIKit

struct AboutView: View {
    private enum Profile {
        static let name = "Amran"
        static let role = "iOS Developer"
        static let bio = "Belajar Fundamental Aplikasi iOS | Submission Aplikasi Bentuk Katalog"
        static let photoAssetName = "myphoto"
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                avatarView

                Text(Profile.name)
                    .font(.title2)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)

                Text(Profile.role)
                    .font(.subheadline)
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.accentColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text(Profile.bio)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.horizontal, 24)
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.large)
    }

    @ViewBuilder
    private var avatarView: some View {
        if let customPhoto = UIImage(named: Profile.photoAssetName),
           customPhoto.size.width > 0,
           customPhoto.size.height > 0 {
            let alignment: Alignment = customPhoto.size.height >= customPhoto.size.width ? .top : .center

            Image(uiImage: customPhoto)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 120, alignment: alignment)
                .background(Color(.tertiarySystemFill))
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.accentColor, lineWidth: 3)
                )
        } else {
            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .foregroundStyle(Color.accentColor)
                .background(Color(.tertiarySystemFill))
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.accentColor, lineWidth: 3)
                )
        }
    }
}
