import SwiftUI

struct ShimmerGameRowView: View {
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ShimmerView(cornerRadius: 8)
                .frame(width: 96, height: 96)

            VStack(alignment: .leading, spacing: 12) {
                ShimmerView(cornerRadius: 8)
                    .frame(height: 20)

                ShimmerView(cornerRadius: 8)
                    .frame(width: 140, height: 14)

                ShimmerView(cornerRadius: 8)
                    .frame(width: 90, height: 14)
            }
            .padding(.top, 4)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
