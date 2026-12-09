import SwiftUI

struct ErrorStateView: View {
    let error   : NetworkError
    let onRetry : () -> Void

    private var iconName: String {
        error.isNetworkLoss ? "wifi.slash" : "exclamationmark.triangle"
    }

    private var titleText: String {
        error.isNetworkLoss ? "Connection Lost" : "Unable to Load"
    }

    var body: some View {
        ContentUnavailableView {
            Label(titleText, systemImage: iconName)
        } description: {
            Text(error.localizedDescription)
        } actions: {
            Button("Retry", action: onRetry)
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    ErrorStateView(error: .networkUnavailable, onRetry: {})
}
