import Foundation

enum NetworkError: Error, LocalizedError, Equatable, Sendable {
    case invalidURL
    case networkUnavailable
    case timedOut
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingFailed
    case cancelled
    case unknown(String)

    var isNetworkLoss: Bool {
        self == .networkUnavailable || self == .timedOut
    }

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL could not be constructed."
        case .networkUnavailable:
            return "No internet connection. Please check your network and try again."
        case .timedOut:
            return "The request timed out. Please try again."
        case .invalidResponse:
            return "The server returned an unexpected response."
        case .httpError(let statusCode):
            return "Server returned an error (HTTP \(statusCode))."
        case .decodingFailed:
            return "Unable to read vehicle data from the server."
        case .cancelled:
            return "The request was cancelled."
        case .unknown(let message):
            return message
        }
    }

    static func map(_ error: Error) -> NetworkError {
        if let networkError = error as? NetworkError {
            return networkError
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
                 .internationalRoamingOff, .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
                return .networkUnavailable
            case .timedOut:
                return .timedOut
            case .cancelled:
                return .cancelled
            default:
                return .unknown(urlError.localizedDescription)
            }
        }

        if error is DecodingError {
            return .decodingFailed
        }

        if error is CancellationError {
            return .cancelled
        }

        return .unknown(error.localizedDescription)
    }
}
