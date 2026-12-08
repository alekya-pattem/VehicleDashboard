import Foundation

enum VehicleEndpoint: Endpoint {
    case list
    case detail(id: Int)

    var baseURL: URL {
        MockURLProtocol.mockBaseURL
    }

    var path: String {
        switch self {
        case .list:
            return "/vehicles"
        case .detail(let id):
            return "/vehicles/\(id)"
        }
    }

    var method: HTTPMethod {
        .get
    }
}
