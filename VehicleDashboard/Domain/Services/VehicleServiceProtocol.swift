import Foundation

protocol VehicleServiceProtocol: Sendable {
    func fetchVehicles() async throws -> [Vehicle]
    func fetchVehicle(id: Int) async throws -> Vehicle
}
