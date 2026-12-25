import Alamofire
import Foundation

protocol RemoteDataSourceProtocol {
    func fetchGames(pageSize: Int, searchQuery: String?) async throws -> [GameResponse]
    func fetchGameDetail(id: Int) async throws -> GameDetailResponse
}

final class RAWGRemoteDataSource: RemoteDataSourceProtocol {
    private let session: Session
    private let decoder: JSONDecoder

    init(session: Session) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetchGames(pageSize: Int, searchQuery: String?) async throws -> [GameResponse] {
        var parameters: Parameters = [
            "page_size": pageSize
        ]
        if let query = searchQuery?.trimmingCharacters(in: .whitespacesAndNewlines), !query.isEmpty {
            parameters["search"] = query
        }

        let response: GameListResponse = try await request(path: "/games", parameters: parameters)
        return response.results
    }

    func fetchGameDetail(id: Int) async throws -> GameDetailResponse {
        try await request(path: "/games/\(id)", parameters: [:])
    }

    private func request<T: Decodable & Sendable>(
        path: String,
        parameters: Parameters
    ) async throws -> T {
        guard APIConfig.isAPIKeyConfigured else {
            throw DomainError.missingAPIKey
        }

        var allParameters = parameters
        allParameters["key"] = APIConfig.apiKey

        let dataResponse = await session.request(
            APIConfig.baseURL + path,
            method: .get,
            parameters: allParameters,
            encoding: URLEncoding.default
        )
        .validate(statusCode: 200..<300)
        .serializingDecodable(T.self, decoder: decoder)
        .response

        switch dataResponse.result {
        case .success(let decoded):
            return decoded
        case .failure(let afError):
            throw mapAlamofireError(afError, response: dataResponse.response)
        }
    }

    private func mapAlamofireError(_ error: AFError, response: HTTPURLResponse?) -> DomainError {
        if let statusCode = response?.statusCode, !(200...299).contains(statusCode) {
            return .invalidResponse(statusCode: statusCode)
        }

        switch error {
        case .invalidURL:
            return .invalidURL
        case .responseValidationFailed(let reason):
            if case .unacceptableStatusCode(let code) = reason {
                return .invalidResponse(statusCode: code)
            }
            return .transport(error.localizedDescription)
        case .responseSerializationFailed(let reason):
            if case .inputDataNilOrZeroLength = reason {
                return .noData
            }
            return .decodingFailed
        default:
            let underlying = error.underlyingError ?? error
            return .transport(underlying.localizedDescription)
        }
    }
}
