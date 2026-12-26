import Foundation

nonisolated enum DomainError: LocalizedError, Equatable {
    case missingAPIKey
    case invalidURL
    case invalidResponse(statusCode: Int)
    case noData
    case decodingFailed
    case transport(String)
    case storageFailed(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "API Key RAWG belum diisi. Silakan masukkan API Key di APIConfig.swift."
        case .invalidURL:
            return "URL permintaan tidak valid."
        case .invalidResponse(let statusCode):
            if statusCode == 401 || statusCode == 403 {
                return "API Key RAWG tidak valid atau ditolak (HTTP \(statusCode))."
            }
            return "Server mengembalikan respons error (HTTP \(statusCode))."
        case .noData:
            return "Tidak ada data yang diterima dari server."
        case .decodingFailed:
            return "Gagal memproses data dari server."
        case .transport(let message):
            return "Koneksi bermasalah: \(message)"
        case .storageFailed(let message):
            return "Gagal menyimpan atau memuat data: \(message)"
        }
    }
}

nonisolated struct NamedItemModel: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let slug: String?
}

nonisolated struct GameModel: Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
    let released: String?
    let backgroundImage: String?
    let rating: Double
    let ratingsCount: Int?
    let metacritic: Int?
    let genres: [NamedItemModel]
    let platforms: [NamedItemModel]
}

nonisolated struct GameDetailModel: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let descriptionRaw: String?
    let released: String?
    let backgroundImage: String?
    let backgroundImageAdditional: String?
    let rating: Double
    let ratingsCount: Int?
    let metacritic: Int?
    let playtime: Int?
    let website: String?
    let genres: [NamedItemModel]
    let developers: [NamedItemModel]
    let publishers: [NamedItemModel]
    let platforms: [NamedItemModel]

    func toGameModel() -> GameModel {
        GameModel(
            id: id,
            name: name,
            released: released,
            backgroundImage: backgroundImage,
            rating: rating,
            ratingsCount: ratingsCount,
            metacritic: metacritic,
            genres: genres,
            platforms: platforms
        )
    }
}
