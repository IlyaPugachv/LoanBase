import SwiftUI

struct CategoryEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let existing: Category?
    let onSave: (Category) -> Void

    @State private var name: String = ""
    @State private var icon: String = ""
    @State private var spent: String = ""
    @State private var ghost: String = ""
    @State private var trend: TrendDirection = .flat
    @State private var risk: CategoryRisk = .medium

    init(existing: Category? = nil, onSave: @escaping (Category) -> Void) {
        self.existing = existing
        self.onSave = onSave
        _name = State(initialValue: existing?.name ?? "")
        _icon = State(initialValue: existing?.icon ?? "cart")
        _spent = State(initialValue: existing.map { String(format: "%.0f", $0.spent) } ?? "")
        _ghost = State(initialValue: existing.map { String(format: "%.0f", $0.ghost) } ?? "")
        _trend = State(initialValue: existing?.trend ?? .flat)
        _risk = State(initialValue: existing?.risk ?? .medium)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        FormField(title: "Name", placeholder: "Groceries", text: $name)
                        FormField(title: "Icon (SF Symbol)", placeholder: "cart", text: $icon)
                        FormField(title: "Spent ($)", placeholder: "120", text: $spent)
                        FormField(title: "Ghost target ($)", placeholder: "140", text: $ghost)

                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text("Trend")
                                .textStyle(.caption)
                                .foregroundStyle(Color.textOnSecondary)
                            Picker("Trend", selection: $trend) {
                                ForEach(TrendDirection.allCases) { value in
                                    Text(value.rawValue.capitalized)
                                        .textStyle(.chip)
                                        .foregroundStyle(Color.textOnSecondary)
                                        .tag(value)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text("Risk")
                                .textStyle(.caption)
                                .foregroundStyle(Color.textOnSecondary)
                            Picker("Risk", selection: $risk) {
                                ForEach(CategoryRisk.allCases) { value in
                                    Text(value.rawValue.capitalized)
                                        .textStyle(.chip)
                                        .foregroundStyle(Color.textOnSecondary)
                                        .tag(value)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                }

                PrimaryButton(title: existing == nil ? "Create category" : "Save changes") {
                    let category = Category(
                        id: existing?.id ?? UUID().uuidString,
                        name: name.isEmpty ? "Untitled" : name,
                        icon: icon.isEmpty ? "cart" : icon,
                        spent: Double(spent) ?? 0,
                        ghost: Double(ghost) ?? 0,
                        trend: trend,
                        risk: risk
                    )
                    onSave(category)
                    dismiss()
                }
                .accessibilityIdentifier(existing == nil ? "category_create" : "category_save")
            }
            .padding(Spacing.l)
        }
        .navigationTitle(existing == nil ? "New category" : "Edit category")
        .background(Color.surfacePrimary)
    }
}

#Preview {
    NavigationStack {
        CategoryEditorView(existing: Category(id: "c1", name: "Groceries", icon: "cart", spent: 120, ghost: 140, trend: .down, risk: .low)) { _ in }
    }
}
