import SwiftUI

struct VehicleDetailView: View {
    
    //MARK: - Properties
    @StateObject private var viewModel: VehicleDetailViewModel
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    init(
        vehicle: Vehicle,
        vehicleService: VehicleServiceProtocol,
        onVehicleUpdated: ((Vehicle) -> Void)? = nil
    ) {
        _viewModel = StateObject(
            wrappedValue: VehicleDetailViewModel(
                vehicle: vehicle,
                vehicleService: vehicleService,
                onVehicleUpdated: onVehicleUpdated
            )
        )
    }

    //MARK: - Body
    var body: some View {
        List {
            VStack(alignment: .leading, spacing: 16) {
                if let error = viewModel.refreshError {
                    NetworkErrorBanner(
                        error: error,
                        onRetry: {
                            Task {
                                await viewModel.refreshVehicle()
                            }
                        },
                        onDismiss: {
                            viewModel.dismissError()
                        }
                    )
                }

                headerCard
                telemetryGrid
                lastUpdatedCard
            }
            .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .refreshable {
            await viewModel.refreshVehicle(isPullToRefresh: true)
        }
        .navigationTitle(viewModel.vehicle.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await viewModel.refreshVehicle()
                    }
                } label: {
                    if viewModel.isButtonRefreshing {
                        ProgressView()
                    } else {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                }
                .disabled(viewModel.isButtonRefreshing)
                .accessibilityLabel("Refresh vehicle details")
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.refreshError)
    }

    private var headerCard: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.vehicle.displayName)
                    .font(.title3.weight(.bold))

                Text("Model: \(viewModel.vehicle.displayModel)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            StatusBadgeView(status: viewModel.vehicle.displayStatus)
        }
        .padding(16)
        .cardBackground()
    }

    private var telemetryGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            TelemetryCardView(
                title: "Battery",
                value: viewModel.vehicle.batteryText
            )
            TelemetryCardView(
                title: "Estimated Range",
                value: viewModel.vehicle.rangeText
            )
            TelemetryCardView(
                title: "Current Speed",
                value: viewModel.vehicle.speedText
            )
            TelemetryCardView(
                title: "Odometer",
                value: viewModel.vehicle.odometerText
            )
        }
    }

    private var lastUpdatedCard: some View {
        HStack {
            Text("Last Updated")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text(viewModel.vehicle.formattedLastUpdated)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
        }
        .padding(14)
        .cardBackground()
    }
}

#Preview {
    NavigationStack {
        VehicleDetailView(
            vehicle: Vehicle(
                vehicleID: 1,
                name: "Simple One",
                model: "3.7 kWh",
                battery: 72,
                range: 118,
                speed: 45,
                odometer: 5420,
                status: "ONLINE",
                lastUpdated: "2026-09-07T10:30:00"
            ),
            vehicleService: AppDependencies.shared.vehicleService
        )
    }
}
