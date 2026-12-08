import Foundation

actor MockVehicleStore {
    static let shared = MockVehicleStore()

    private struct Record: Codable {
        let id: Int?
        var name: String?
        var model: String?
        var battery: Int?
        var range: Int?
        var speed: Int?
        var odometer: Int?
        var status: String?
        var lastUpdated: String?
    }

    private var records: [Record]
    private let encoder = JSONEncoder()

    private init() {
        self.records = Self.loadInitialRecords()
    }

    func allVehiclesData() throws -> Data {
        try encoder.encode(records)
    }

    func refreshedVehicleData(id: Int) throws -> Data? {
        guard let index = records.firstIndex(where: { $0.id == id }) else {
            return nil
        }

        var record = records[index]
        record.lastUpdated = DateFormatting.apiTimestamp(from: Date())

        if record.status?.uppercased() == "ONLINE" {
            if let currentBattery = record.battery {
                let delta = Int.random(in: -2...1)
                let updatedBattery = max(1, min(100, currentBattery + delta))
                record.battery = updatedBattery
                record.range = max(2, Int((Double(updatedBattery) * 1.64).rounded()))
            }
            record.speed = Int.random(in: 18...64)
            if let currentOdometer = record.odometer {
                record.odometer = currentOdometer + Int.random(in: 1...3)
            }
        } else {
            record.speed = 0
        }

        records[index] = record
        return try encoder.encode(record)
    }

    private static func loadInitialRecords() -> [Record] {
        let decoder = JSONDecoder()
        if let url = Bundle.main.url(forResource: "vehicles", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? decoder.decode([Record].self, from: data) {
            return decoded
        }

        // Fallback seed in case bundle lookup isn't available (e.g., Xcode Previews).
        return [
            Record(
                id: 1,
                name: "Simple One",
                model: "3.7 kWh",
                battery: 72,
                range: 118,
                speed: 45,
                odometer: 5420,
                status: "ONLINE",
                lastUpdated: "2026-09-07T10:30:00"
            ),
            Record(
                id: 2,
                name: "Simple Dot One",
                model: "3.7 kWh",
                battery: 88,
                range: 141,
                speed: 32,
                odometer: 2185,
                status: "ONLINE",
                lastUpdated: "2026-09-07T10:28:15"
            ),
            Record(
                id: 3,
                name: "Simple OneS",
                model: "3.7 kWh",
                battery: 19,
                range: 29,
                speed: 0,
                odometer: 8910,
                status: "OFFLINE",
                lastUpdated: "2026-09-07T08:12:40"
            )
        ]
    }
}
