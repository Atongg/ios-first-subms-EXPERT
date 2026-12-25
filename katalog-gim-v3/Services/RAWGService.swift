import Alamofire
import Foundation

enum NetworkError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case invalidResponse(statusCode: Int)
    case noData
    case decodingFailed(Error)
    case transport(Error)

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
        case .transport(let error):
            return "Koneksi bermasalah: \(error.localizedDescription)"
        }
    }
}

final class RAWGService {
    static let shared = RAWGService()

    private let session: Session
    private let decoder: JSONDecoder

    init(session: Session = .default) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetchGames(
        pageSize: Int = APIConfig.defaultPageSize,
        searchQuery: String? = nil
    ) async throws -> [Game] {
        var parameters: Parameters = [
            "page_size": pageSize
        ]
        if let query = searchQuery?.trimmingCharacters(in: .whitespacesAndNewlines), !query.isEmpty {
            parameters["search"] = query
        }

        let response: GameListResponse = try await request(path: "/games", parameters: parameters)
        return response.results
    }

    func fetchGameDetail(id: Int) async throws -> GameDetail {
        try await request(path: "/games/\(id)", parameters: [:])
    }

    private func request<T: Decodable & Sendable>(
        path: String,
        parameters: Parameters
    ) async throws -> T {
        guard APIConfig.isAPIKeyConfigured else {
            throw NetworkError.missingAPIKey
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

    private func mapAlamofireError(_ error: AFError, response: HTTPURLResponse?) -> NetworkError {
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
            return .transport(error)
        case .responseSerializationFailed(let reason):
            switch reason {
            case .inputDataNilOrZeroLength:
                return .noData
            case .decodingFailed(let decodingError):
                return .decodingFailed(decodingError)
            default:
                return .decodingFailed(error)
            }
        default:
            return .transport(error.underlyingError ?? error)
        }
    }
}
