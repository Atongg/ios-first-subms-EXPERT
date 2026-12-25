import Foundation

nonisolated struct GameListResponse: Decodable, Sendable {
    let count: Int?
    let next: String?
    let previous: String?
    let results: [GameResponse]
}

nonisolated struct GameResponse: Decodable, Sendable {
    let id: Int
    let name: String
    let released: String?
    let backgroundImage: String?
    let rating: Double
    let ratingsCount: Int?
    let metacritic: Int?
    let genres: [NamedItemResponse]?
    let platforms: [PlatformWrapperResponse]?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case released
        case backgroundImage = "background_image"
        case rating
        case ratingsCount = "ratings_count"
        case metacritic
        case genres
        case platforms
    }
}

nonisolated struct GameDetailResponse: Decodable, Sendable {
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
    let genres: [NamedItemResponse]?
    let developers: [NamedItemResponse]?
    let publishers: [NamedItemResponse]?
    let platforms: [PlatformWrapperResponse]?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case descriptionRaw = "description_raw"
        case released
        case backgroundImage = "background_image"
        case backgroundImageAdditional = "background_image_additional"
        case rating
        case ratingsCount = "ratings_count"
        case metacritic
        case playtime
        case website
        case genres
        case developers
        case publishers
        case platforms
    }
}

nonisolated struct NamedItemResponse: Decodable, Sendable {
    let id: Int
    let name: String
    let slug: String?
}

nonisolated struct PlatformWrapperResponse: Decodable, Sendable {
    let platform: NamedItemResponse
}
