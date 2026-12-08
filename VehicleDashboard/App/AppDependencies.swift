import Foundation

final class AppDependencies {
    static let shared = AppDependencies()

    let vehicleService: VehicleServiceProtocol

    init(vehicleService: VehicleServiceProtocol? = nil) {
        if let vehicleService {
            self.vehicleService = vehicleService
        } else {
            let configuration = URLSessionConfiguration.ephemeral
            configuration.protocolClasses = [MockURLProtocol.self]
            let session = URLSession(configuration: configuration)
            let apiClient = APIClient(session: session)
            self.vehicleService = VehicleService(networkClient: apiClient)
        }
    }

    @MainActor
    func makeVehicleListViewModel() -> VehicleListViewModel {
        VehicleListViewModel(vehicleService: vehicleService)
    }

    @MainActor
    func makeVehicleDetailViewModel(
        vehicle: Vehicle,
        onVehicleUpdated: ((Vehicle) -> Void)? = nil
    ) -> VehicleDetailViewModel {
        VehicleDetailViewModel(
            vehicle: vehicle,
            vehicleService: vehicleService,
            onVehicleUpdated: onVehicleUpdated
        )
    }
}
