import SwiftUI

struct TimelineRowView: View {
    let event: TimelineEvent

    private var impactText: String {
        switch event.impact {
        case .positive: return "Ahead"
        case .neutral: return "On track"
        case .negative: return "Over"
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.m) {
            VStack(spacing: Spacing.xs) {
                Circle()
                    .fill(Color.accentPrimary)
                    .frame(width: 10, height: 10)
                Rectangle()
                    .fill(Color.border)
                    .frame(width: 2)
            }
            .padding(.top, Spacing.s)

            GhostCard {
                VStack(alignment: .leading, spacing: Spacing.s) {
                    Text(event.title)
                        .textStyle(.body)
                        .foregroundStyle(Color.textOnSecondary)
                    Text("\(event.category) · \(Self.timeFormatter.string(from: event.time))")
                        .textStyle(.caption)
                        .foregroundStyle(Color.textOnSecondary)
                    HStack {
                        Text("$\(event.amount, specifier: "%.2f")")
                            .textStyle(.titleMedium)
                            .foregroundStyle(Color.textOnSecondary)
                        Spacer(minLength: Spacing.s)
                        StatusBadge(title: impactText)
                    }
                }
            }
        }
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
