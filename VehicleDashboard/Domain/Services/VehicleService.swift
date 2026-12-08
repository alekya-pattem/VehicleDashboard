import Foundation

struct VehicleService: VehicleServiceProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }

    func fetchVehicles() async throws -> [Vehicle] {
        try await networkClient.request(VehicleEndpoint.list)
    }

    func fetchVehicle(id: Int) async throws -> Vehicle {
        try await networkClient.request(VehicleEndpoint.detail(id: id))
    }
}
