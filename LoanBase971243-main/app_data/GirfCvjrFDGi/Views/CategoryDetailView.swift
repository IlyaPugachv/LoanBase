import SwiftUI

struct CategoryDetailView: View {
    let category: Category
    let actions: [ActionStep]
    let onUpdate: (Category) -> Void
    let onDelete: () -> Void
    let store: GhostDataStore
    @State private var showActionPlan = false
    @State private var showEdit = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Text(category.name)
                            .textStyle(.titleLarge)
                            .foregroundStyle(Color.textOnSecondary)
                        SplitBarView(spent: category.spent, ghost: category.ghost)
                        HStack {
                            MetricRow(title: "Spent", value: String(format: "$%.0f", category.spent))
                            MetricRow(title: "Ghost", value: String(format: "$%.0f", category.ghost))
                        }
                    }
                }

                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Text("Trend")
                            .textStyle(.titleMedium)
                            .foregroundStyle(Color.textOnSecondary)
                        TrendChartView(points: TrendLibrary.points(for: category.id))
                            .frame(height: 120)
                    }
                }

                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Text("Top moments")
                            .textStyle(.titleMedium)
                            .foregroundStyle(Color.textOnSecondary)
                        if actions.isEmpty {
                            Text("No actions yet. Create data or enable demo in Settings.")
                                .textStyle(.body)
                                .foregroundStyle(Color.textOnSecondary)
                        } else {
                            ForEach(actions.prefix(2)) { action in
                                HStack {
                                    Image(systemName: action.completed ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(action.completed ? Color.success : Color.border)
                                    VStack(alignment: .leading, spacing: Spacing.xs) {
                                        Text(action.title)
                                            .textStyle(.body)
                                            .foregroundStyle(Color.textOnSecondary)
                                        Text(action.detail)
                                            .textStyle(.caption)
                                            .foregroundStyle(Color.textOnSecondary)
                                    }
                                    Spacer(minLength: Spacing.s)
                                }
                            }
                        }
                    }
                }

                PrimaryButton(title: "Open action plan") {
                    showActionPlan = true
                }
                .accessibilityIdentifier("open_action_plan")

                Button(action: {
                    onDelete()
                    dismiss()
                }) {
                    Text("Delete category")
                        .textStyle(.button)
                        .foregroundStyle(Color.textOnSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: LayoutConstants.buttonHeight)
                        .background(Color.surfaceTertiary)
                        .cornerRadius(LayoutConstants.pillCornerRadius)
                }
                .accessibilityIdentifier("category_delete")
            }
            .padding(Spacing.l)
        }
        .navigationTitle("Category")
        .background(Color.surfacePrimary)
        .sheet(isPresented: $showActionPlan) {
            ActionPlanView(store: store)
        }
        .sheet(isPresented: $showEdit) {
            NavigationStack {
                CategoryEditorView(existing: category) { updated in
                    onUpdate(updated)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Edit") { showEdit = true }
                    .foregroundStyle(Color.textOnPrimary)
                    .accessibilityIdentifier("category_edit")
            }
        }
    }
}

struct TrendChartView: View {
    let points: [CategoryTrendPoint]

    var body: some View {
        GeometryReader { proxy in
            let maxValue = points.map(\.value).max() ?? 1
            HStack(alignment: .bottom, spacing: Spacing.s) {
                ForEach(points) { point in
                    VStack(spacing: Spacing.xs) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.accentPrimary)
                            .frame(height: max(10, proxy.size.height * CGFloat(point.value / maxValue)))
                        Text(point.label)
                            .textStyle(.caption)
                            .foregroundStyle(Color.textOnSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

#Preview {
    PreviewDemoData.enable()
    let category = Category(id: "groceries", name: "Groceries", icon: "cart", spent: 120, ghost: 140, trend: .down, risk: .low)
    return NavigationStack {
        CategoryDetailView(category: category, actions: [
            ActionStep(id: "a1", title: "Cook at home", detail: "Swap lunch", completed: false),
            ActionStep(id: "a2", title: "Plan snacks", detail: "Set snack cap", completed: true)
        ], onUpdate: { _ in }, onDelete: {}, store: GhostDataStore())
    }
}
