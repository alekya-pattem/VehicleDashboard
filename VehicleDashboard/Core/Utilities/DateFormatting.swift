import Foundation

/// Parses API timestamps (including ISO-8601 without timezone offset) and formats them for display.
nonisolated enum DateFormatting {
    static func parseAPIDate(_ value: String?) -> Date? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty else {
            return nil
        }

        if let date = makeAPIFormatter().date(from: value) {
            return date
        }

        return ISO8601DateFormatter().date(from: value)
    }

    static func apiTimestamp(from date: Date) -> String {
        makeAPIFormatter().string(from: date)
    }

    static func displayString(from apiDateString: String?) -> String {
        guard let raw = apiDateString?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            return "--"
        }

        guard let date = parseAPIDate(raw) else {
            return raw
        }

        return date.formatted(date: .abbreviated, time: .shortened)
    }

    private static func makeAPIFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formatter
    }
}
