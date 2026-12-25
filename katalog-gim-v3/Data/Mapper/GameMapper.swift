import Foundation

nonisolated enum GameMapper {
    static func mapResponseToDomain(_ response: GameResponse) -> GameModel {
        GameModel(
            id: response.id,
            name: response.name,
            released: response.released,
            backgroundImage: response.backgroundImage,
            rating: response.rating,
            ratingsCount: response.ratingsCount,
            metacritic: response.metacritic,
            genres: (response.genres ?? []).map(mapNamedItemToDomain),
            platforms: (response.platforms ?? []).map { mapNamedItemToDomain($0.platform) }
        )
    }

    static func mapDetailResponseToDomain(_ response: GameDetailResponse) -> GameDetailModel {
        GameDetailModel(
            id: response.id,
            name: response.name,
            descriptionRaw: response.descriptionRaw,
            released: response.released,
            backgroundImage: response.backgroundImage,
            backgroundImageAdditional: response.backgroundImageAdditional,
            rating: response.rating,
            ratingsCount: response.ratingsCount,
            metacritic: response.metacritic,
            playtime: response.playtime,
            website: response.website,
            genres: (response.genres ?? []).map(mapNamedItemToDomain),
            developers: (response.developers ?? []).map(mapNamedItemToDomain),
            publishers: (response.publishers ?? []).map(mapNamedItemToDomain),
            platforms: (response.platforms ?? []).map { mapNamedItemToDomain($0.platform) }
        )
    }

    static func mapEntityToDomain(_ entity: FavoriteGameEntity) -> GameModel {
        GameModel(
            id: Int(entity.id),
            name: entity.name,
            released: entity.released,
            backgroundImage: entity.backgroundImage,
            rating: entity.rating,
            ratingsCount: entity.ratingsCount?.intValue,
            metacritic: entity.metacritic?.intValue,
            genres: [],
            platforms: []
        )
    }

    static func populate(
        entity: FavoriteGameEntity,
        from game: GameModel,
        createdAt: Date = Date()
    ) {
        entity.id = Int64(game.id)
        entity.name = game.name
        entity.released = game.released
        entity.backgroundImage = game.backgroundImage
        entity.rating = game.rating
        entity.ratingsCount = game.ratingsCount.map { NSNumber(value: $0) }
        entity.metacritic = game.metacritic.map { NSNumber(value: $0) }
        entity.createdAt = createdAt
    }

    private static func mapNamedItemToDomain(_ item: NamedItemResponse) -> NamedItemModel {
        NamedItemModel(id: item.id, name: item.name, slug: item.slug)
    }
}
