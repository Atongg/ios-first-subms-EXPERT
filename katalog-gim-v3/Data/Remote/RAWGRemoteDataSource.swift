import Alamofire
import Foundation
@preconcurrency import RxSwift

protocol RemoteDataSourceProtocol {
    func fetchGames(pageSize: Int, searchQuery: String?) -> Observable<[GameResponse]>
    func fetchGameDetail(id: Int) -> Observable<GameDetailResponse>
}

nonisolated final class RAWGRemoteDataSource: RemoteDataSourceProtocol {
    private let session: Session
    private let decoder: JSONDecoder

    init(session: Session) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    func fetchGames(pageSize: Int, searchQuery: String?) -> Observable<[GameResponse]> {
        var parameters: Parameters = [
            "page_size": pageSize
        ]
        if let query = searchQuery?.trimmingCharacters(in: .whitespacesAndNewlines), !query.isEmpty {
            parameters["search"] = query
        }

        let listObservable: Observable<GameListResponse> = request(path: "/games", parameters: parameters)
        return listObservable.map(\.results)
    }

    func fetchGameDetail(id: Int) -> Observable<GameDetailResponse> {
        request(path: "/games/\(id)", parameters: [:])
    }

    private func request<T: Decodable & Sendable>(
        path: String,
        parameters: Parameters
    ) -> Observable<T> {
        guard APIConfig.isAPIKeyConfigured else {
            return .error(DomainError.missingAPIKey)
        }

        var allParameters = parameters
        allParameters["key"] = APIConfig.apiKey

        let urlString = APIConfig.baseURL + path
        let decoder = self.decoder
        let session = self.session

        return Observable.create { observer in
            let dataRequest = session.request(
                urlString,
                method: .get,
                parameters: allParameters,
                encoding: URLEncoding.default
            )
            .validate(statusCode: 200..<300)
            .responseDecodable(of: T.self, decoder: decoder) { response in
                switch response.result {
                case .success(let decoded):
                    observer.onNext(decoded)
                    observer.onCompleted()
                case .failure(let afError):
                    observer.onError(Self.mapAlamofireError(afError, response: response.response))
                }
            }

            return Disposables.create {
                dataRequest.cancel()
            }
        }
    }

    private static func mapAlamofireError(_ error: AFError, response: HTTPURLResponse?) -> DomainError {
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
