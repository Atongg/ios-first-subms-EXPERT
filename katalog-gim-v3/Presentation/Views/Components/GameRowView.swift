import SwiftUI

struct GameRowView: View {
    let game: GameModel

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RemoteImageView(
                urlString: game.backgroundImage,
                loadingText: "Memuat...",
                cornerRadius: 10
            )
            .frame(width: 96, height: 96)

            VStack(alignment: .leading, spacing: 6) {
                Text(game.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text("Rilis: \(DateFormatterHelper.formatReleaseDate(game.released))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    Text(String(format: "★ %.2f / 5.0", game.rating))
                        .font(.footnote)
                        .foregroundStyle(.orange)

                    if let metacritic = game.metacritic {
                        Text("\(metacritic)")
                            .font(.caption2)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(metacriticColor(for: metacritic))
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 2)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func metacriticColor(for score: Int) -> Color {
        if score >= 75 {
            return .green
        }
        if score >= 50 {
            return .orange
        }
        return .red
    }
}
