import SwiftUI

struct VehicleRowView: View {
    let vehicle: Vehicle

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(vehicle.displayName)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(vehicle.displayModel)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                StatusBadgeView(status: vehicle.displayStatus)
            }

            HStack(spacing: 16) {
                Text("Battery: \(vehicle.batteryText)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)

                Text("Range: \(vehicle.rangeText)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)

                Spacer()
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    List {
        VehicleRowView(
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
            )
        )
        VehicleRowView(
            vehicle: Vehicle(
                vehicleID: 2,
                name: "Simple OneS",
                model: nil,
                battery: 19,
                range: nil,
                speed: 0,
                odometer: 8910,
                status: "OFFLINE",
                lastUpdated: nil
            )
        )
    }
}
