import Foundation

struct Vehicle: Decodable, Identifiable, Hashable, Sendable {
    let vehicleID   : Int?
    let name        : String?
    let model       : String?
    let battery     : Int?
    let range       : Int?
    let speed       : Int?
    let odometer    : Int?
    let status      : String?
    let lastUpdated : String?

    private let fallbackID = UUID()

    var id: String {
        vehicleID.map(String.init) ?? fallbackID.uuidString
    }

    private enum CodingKeys: String, CodingKey {
        case vehicleID = "id"
        case name, model, battery, range, speed, odometer, status, lastUpdated
    }
}

extension Vehicle {
    var displayName: String {
        trimmed(name) ?? "Unknown Vehicle"
    }

    var displayModel: String {
        trimmed(model) ?? "--"
    }

    var batteryText: String {
        battery.map { "\($0)%" } ?? "--"
    }

    var rangeText: String {
        range.map { "\($0) km" } ?? "--"
    }

    var speedText: String {
        speed.map { "\($0) km/h" } ?? "--"
    }

    var odometerText: String {
        odometer.map { "\($0.formatted()) km" } ?? "--"
    }

    var displayStatus: String {
        trimmed(status) ?? "--"
    }

    var formattedLastUpdated: String {
        DateFormatting.displayString(from: lastUpdated)
    }

    private func trimmed(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty else {
            return nil
        }
        return value
    }
}
