import SwiftUI

struct ShimmerView: View {
    var cornerRadius: CGFloat = 8

    @State private var phase: CGFloat = -1

    var body: some View {
        GeometryReader { geometry in
            let width = max(geometry.size.width, 1)

            Color(.secondarySystemFill)
                .overlay(
                    LinearGradient(
                        colors: [
                            Color(.secondarySystemFill),
                            Color(.tertiarySystemBackground),
                            Color(.secondarySystemFill)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: width * 1.5)
                    .offset(x: phase * width * 1.5)
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .onAppear {
            withAnimation(.linear(duration: 1.25).repeatForever(autoreverses: false)) {
                phase = 1
            }
        }
    }
}
