import SwiftUI

@main
struct VehicleDashboardApp: App {
    private let dependencies = AppDependencies.shared

    var body: some Scene {
        WindowGroup {
            VehicleListView(vehicleService: dependencies.vehicleService)
        }
    }
}
