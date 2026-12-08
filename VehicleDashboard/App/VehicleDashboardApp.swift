//
//  VehicleDashboardApp.swift
//  VehicleDashboard
//
//  Created by swathipriya pattem on 07/12/26.
//

import SwiftUI

@main
struct VehicleDashboardApp: App {
    private let dependencies = AppDependencies.shared

    var body: some Scene {
        WindowGroup {
            VehicleListView(
                viewModel           : dependencies.makeVehicleListViewModel(),
                makeDetailViewModel : { vehicle, onUpdated in
                    dependencies.makeVehicleDetailViewModel(
                        vehicle             : vehicle,
                        onVehicleUpdated    : onUpdated
                    )
                }
            )
        }
    }
}
