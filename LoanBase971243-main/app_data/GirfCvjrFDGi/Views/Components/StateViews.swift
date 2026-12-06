import SwiftUI

struct LoadingStateView: View {
    let message: String

    var body: some View {
        VStack(spacing: Spacing.m) {
            ProgressView()
                .tint(.accentPrimary)
            Text(message)
                .textStyle(.body)
                .foregroundStyle(Color.textOnPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.surfacePrimary)
    }
}

struct ErrorStateView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: Spacing.m) {
            Text("Something went wrong")
                .textStyle(.titleMedium)
                .foregroundStyle(Color.textOnPrimary)
            Text(message)
                .textStyle(.caption)
                .foregroundStyle(Color.textOnPrimary)
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Retry", action: retry)
                .accessibilityIdentifier("error_retry")
        }
        .padding(Spacing.l)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.surfacePrimary)
    }
}

struct EmptyStateView: View {
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?

    var body: some View {
        VStack(spacing: Spacing.m) {
            Text(message)
                .textStyle(.body)
                .foregroundStyle(Color.textOnPrimary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                PrimaryButton(title: actionTitle, action: action)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.surfacePrimary)
    }
}
