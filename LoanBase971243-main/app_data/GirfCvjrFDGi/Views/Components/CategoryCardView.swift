import SwiftUI

struct CategoryCardView: View {
    let category: Category

    private var trendLabel: String {
        switch category.trend {
        case .up: return "Rising"
        case .down: return "Dropping"
        case .flat: return "Flat"
        }
    }

    var body: some View {
        GhostCard {
            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack {
                    Image(systemName: category.icon)
                        .foregroundStyle(Color.accentPrimary)
                    Spacer(minLength: Spacing.s)
                    StatusBadge(title: trendLabel)
                }
                Text(category.name)
                    .textStyle(.body)
                    .foregroundStyle(Color.textOnSecondary)
                Text("$\(category.spent, specifier: "%.0f") vs $\(category.ghost, specifier: "%.0f")")
                    .textStyle(.caption)
                    .foregroundStyle(Color.textOnSecondary)
                SplitBarView(spent: category.spent, ghost: category.ghost)
            }
        }
        .frame(height: LayoutConstants.cardHeight)
    }
}
