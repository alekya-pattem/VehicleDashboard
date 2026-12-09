import Foundation
import Combine

@MainActor
final class VehicleListViewModel: ObservableObject {
    
    //MARK: - Properties
    @Published var vehicles     : [Vehicle] = []
    @Published var isLoading    = false
    @Published var initialError : NetworkError?
    @Published var refreshError : NetworkError?
    private let vehicleService  : VehicleServiceProtocol

    init(vehicleService: VehicleServiceProtocol) {
        self.vehicleService = vehicleService
    }

    func loadIfNeeded() async {
        guard vehicles.isEmpty, !isLoading else { return }
        await loadVehicles()
    }

    func loadVehicles() async {
        await performFetch(showLoading: true)
    }

    func refreshVehicles() async {
        await performFetch(showLoading: false)
    }

    func dismissRefreshError() {
        refreshError = nil
    }

    func updateVehicle(_ updatedVehicle: Vehicle) {
        guard let index = vehicles.firstIndex(where: { $0.id == updatedVehicle.id }) else {
            return
        }
        vehicles[index] = updatedVehicle
    }

    private func performFetch(showLoading: Bool) async {
        if showLoading {
            isLoading = true
            initialError = nil
        }
        refreshError = nil

        defer {
            if showLoading {
                isLoading = false
            }
        }

        do {
            vehicles = try await vehicleService.fetchVehicles()
            initialError = nil
        } catch {
            let mapped = NetworkError.map(error)
            guard mapped != .cancelled else { return }

            if vehicles.isEmpty {
                initialError = mapped
            } else {
                refreshError = mapped
            }
        }
    }
}
