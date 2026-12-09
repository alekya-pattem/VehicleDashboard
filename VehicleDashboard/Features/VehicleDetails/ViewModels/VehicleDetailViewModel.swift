import Foundation
import Combine

@MainActor
final class VehicleDetailViewModel: ObservableObject {
    
    //MARK: - Properties
    @Published var vehicle              : Vehicle
    @Published var isButtonRefreshing   = false
    @Published var refreshError         : NetworkError?
    private var isRequestInFlight       = false
    private let vehicleService          : VehicleServiceProtocol
    private let onVehicleUpdated        : ((Vehicle) -> Void)?

    init(
        vehicle: Vehicle,
        vehicleService: VehicleServiceProtocol,
        onVehicleUpdated: ((Vehicle) -> Void)? = nil
    ) {
        self.vehicle = vehicle
        self.vehicleService = vehicleService
        self.onVehicleUpdated = onVehicleUpdated
    }

    //MARK: - Fetch Vehicle API
    func refreshVehicle(isPullToRefresh: Bool = false) async {
        guard !isRequestInFlight else { return }

        guard let id = vehicle.vehicleID else {
            refreshError = .invalidResponse
            return
        }

        isRequestInFlight = true
        if !isPullToRefresh {
            isButtonRefreshing = true
        }
        refreshError = nil

        defer {
            isRequestInFlight = false
            isButtonRefreshing = false
        }

        do {
            let latest = try await vehicleService.fetchVehicle(id: id)
            vehicle = latest
            onVehicleUpdated?(latest)
        } catch {
            let mapped = NetworkError.map(error)
            guard mapped != .cancelled else { return }
            refreshError = mapped
        }
    }

    func dismissError() {
        refreshError = nil
    }
}
