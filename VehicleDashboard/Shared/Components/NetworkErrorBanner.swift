import SwiftUI

struct NetworkErrorBanner: View {
    let error       : NetworkError
    let onRetry     : () -> Void
    let onDismiss   : () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: error.isNetworkLoss ? "wifi.slash" : "exclamationmark.circle.fill")
                .font(.title3)
                .foregroundStyle(.red)

            VStack(alignment: .leading, spacing: 2) {
                Text(error.isNetworkLoss ? "Network Unavailable" : "Refresh Failed")
                    .font(.subheadline.weight(.semibold))
                Text(error.localizedDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            Button("Retry", action: onRetry)
                .font(.caption.weight(.semibold))
                .buttonStyle(.bordered)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss error")
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.red.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(.red.opacity(0.25), lineWidth: 1)
                )
        )
    }
}

#Preview {
    NetworkErrorBanner(
        error: .networkUnavailable,
        onRetry: {},
        onDismiss: {}
    )
    .padding()
}
