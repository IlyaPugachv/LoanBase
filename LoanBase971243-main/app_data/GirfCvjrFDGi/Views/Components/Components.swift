import SwiftUI

struct SectionHeaderView: View {
    let title: String
    let subtitle: String?
    let actionTitle: String?
    let action: (() -> Void)?

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .textStyle(.titleMedium)
                    .foregroundStyle(Color.textOnPrimary)
                if let subtitle {
                    Text(subtitle)
                        .textStyle(.caption)
                        .foregroundStyle(Color.textOnPrimary)
                }
            }
            Spacer(minLength: Spacing.s)
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .textStyle(.chip)
                        .foregroundStyle(Color.textOnAccent)
                        .padding(.horizontal, Spacing.m)
                        .padding(.vertical, Spacing.s)
                        .background(Color.actionFill)
                        .cornerRadius(LayoutConstants.pillCornerRadius)
                }
                .frame(minHeight: LayoutConstants.buttonHeight)
                .accessibilityIdentifier("section_header_action_\(title)")
            }
        }
        .padding(.horizontal, Spacing.l)
    }
}

struct GhostCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(Spacing.l)
            .frame(maxWidth: .infinity)
            .background(Color.surfaceSecondary)
            .cornerRadius(LayoutConstants.cardCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                    .stroke(Color.border, lineWidth: 1)
            )
    }
}

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .textStyle(.button)
                .foregroundStyle(Color.textOnAccent)
                .frame(maxWidth: .infinity)
                .frame(height: LayoutConstants.buttonHeight)
                .background(Color.actionFill)
                .cornerRadius(LayoutConstants.pillCornerRadius)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .textStyle(.chip)
                .foregroundStyle(isSelected ? Color.textOnAccent : Color.textOnSecondary)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.s)
                .background(isSelected ? Color.accentPrimary : Color.surfaceTertiary)
                .cornerRadius(LayoutConstants.pillCornerRadius)
        }
        .frame(minHeight: LayoutConstants.buttonHeight)
        .accessibilityIdentifier("filter_chip_\(title)")
    }
}

struct StatusBadge: View {
    let title: String

    var body: some View {
        Text(title)
            .textStyle(.chip)
            .foregroundStyle(Color.textOnSecondary)
            .padding(.horizontal, Spacing.s)
            .padding(.vertical, Spacing.xs)
            .background(Color.surfaceTertiary)
            .cornerRadius(LayoutConstants.pillCornerRadius)
    }
}

struct RingProgressView: View {
    let progress: Double
    let label: String

    var body: some View {
        VStack(spacing: Spacing.s) {
            ZStack {
                Circle()
                    .stroke(Color.border, lineWidth: 8)
                Circle()
                    .trim(from: 0, to: max(0.05, min(progress, 1.0)))
                    .stroke(Color.accentPrimary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(progress * 100))%")
                    .textStyle(.chip)
                    .foregroundStyle(Color.textOnSecondary)
            }
            .frame(width: LayoutConstants.ringSize, height: LayoutConstants.ringSize)

            Text(label)
                .textStyle(.caption)
                .foregroundStyle(Color.textOnSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

struct SplitBarView: View {
    let spent: Double
    let ghost: Double

    private var ratio: Double {
        guard ghost > 0 else { return 0 }
        return min(spent / ghost, 1.2)
    }

    var body: some View {
        GeometryReader { proxy in
            let baseWidth = proxy.size.width
            let filledWidth = baseWidth * CGFloat(min(ratio, 1.0))
            let warningWidth = baseWidth * CGFloat(max(0, min(ratio - 1, 0.2)))
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.surfaceTertiary)
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.accentPrimary)
                    .frame(width: filledWidth)
                if ratio > 1 && warningWidth > 0 {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.warning)
                        .frame(width: warningWidth)
                        .offset(x: baseWidth - warningWidth)
                }
            }
        }
        .frame(height: 12)
    }
}

struct MetricRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .textStyle(.caption)
                .foregroundStyle(Color.textOnSecondary)
            Spacer(minLength: Spacing.s)
            Text(value)
                .textStyle(.body)
                .foregroundStyle(Color.textOnSecondary)
        }
    }
}

struct FormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title)
                .textStyle(.caption)
                .foregroundStyle(Color.textOnSecondary)
            TextField(
                placeholder,
                text: $text,
                prompt: Text(placeholder).foregroundColor(.textOnSecondary.opacity(0.68))
            )
                .font(TextStyle.body.font)
                .foregroundStyle(Color.textOnSecondary)
                .padding(.horizontal, Spacing.m)
                .frame(height: LayoutConstants.buttonHeight)
                .background(Color.surfaceTertiary)
                .cornerRadius(LayoutConstants.pillCornerRadius)
        }
    }
}
