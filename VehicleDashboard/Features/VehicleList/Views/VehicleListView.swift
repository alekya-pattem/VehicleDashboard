import SwiftUI

struct VehicleListView: View {
    
    //MARK: - Properties
    @StateObject private var viewModel  : VehicleListViewModel
    private let vehicleService          : VehicleServiceProtocol

    init(vehicleService: VehicleServiceProtocol) {
        self.vehicleService = vehicleService
        _viewModel = StateObject(wrappedValue: VehicleListViewModel(vehicleService: vehicleService))
    }

    //MARK: - Body
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                headerView
                contentView
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Vehicle.self) { vehicle in
                VehicleDetailView(
                    vehicle         : vehicle,
                    vehicleService  : vehicleService,
                    onVehicleUpdated: { updated in
                        viewModel.updateVehicle(updated)
                    }
                )
            }
        }
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    private var headerView: some View {
        Text("Vehicles")
            .font(.largeTitle.bold())
            .padding(.horizontal)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var contentView: some View {
        if viewModel.isLoading && viewModel.vehicles.isEmpty {
            ProgressView("Loading vehicles...")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let error = viewModel.initialError, viewModel.vehicles.isEmpty {
            ErrorStateView(error: error) {
                Task {
                    await viewModel.loadVehicles()
                }
            }
        } else if viewModel.vehicles.isEmpty {
            List {
                ContentUnavailableView(
                    "No Vehicles Available",
                    systemImage: "scooter",
                    description: Text("Pull down to refresh and check for vehicles.")
                )
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .refreshable {
                await viewModel.refreshVehicles()
            }
        } else {
            List(viewModel.vehicles) { vehicle in
                NavigationLink(value: vehicle) {
                    VehicleRowView(vehicle: vehicle)
                }
            }
            .listStyle(.insetGrouped)
            .refreshable {
                await viewModel.refreshVehicles()
            }
            .safeAreaInset(edge: .top) {
                if let refreshError = viewModel.refreshError {
                    NetworkErrorBanner(
                        error: refreshError,
                        onRetry: {
                            Task {
                                await viewModel.refreshVehicles()
                            }
                        },
                        onDismiss: {
                            viewModel.dismissRefreshError()
                        }
                    )
                    .padding(.horizontal)
                    .padding(.top, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: viewModel.refreshError)
        }
    }
}

#Preview {
    VehicleListView(vehicleService: AppDependencies.shared.vehicleService)
}
