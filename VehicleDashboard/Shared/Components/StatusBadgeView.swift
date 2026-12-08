import SwiftUI

struct StatusBadgeView: View {
    let status: String

    private var accentColor: Color {
        switch status.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() {
        case "ONLINE":
            return .green
        case "OFFLINE":
            return .red
        default:
            return .orange
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(accentColor)
                .frame(width: 8, height: 8)

            Text(status)
                .font(.caption.weight(.semibold))
                .foregroundStyle(accentColor)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(accentColor.opacity(0.12), in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Status: \(status)")
    }
}

#Preview {
    VStack(spacing: 12) {
        StatusBadgeView(status: "ONLINE")
        StatusBadgeView(status: "OFFLINE")
        StatusBadgeView(status: "STANDBY")
    }
    .padding()
}
