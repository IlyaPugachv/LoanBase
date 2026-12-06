import SwiftUI

struct PlanView: View {
    @ObservedObject var store: GhostDataStore
    @State private var showAddLimit = false

    var body: some View {
        ZStack {
            Color.surfacePrimary
                .ignoresSafeArea()

            switch store.summaryState {
            case .loading:
                LoadingStateView(message: "Preparing your plan")
            case .failed(let message):
                ErrorStateView(message: message) {
                    Task { await store.loadAll(demoEnabled: UserDefaults.standard.bool(forKey: "demoDataEnabled")) }
                }
            case .loaded:
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.l) {
                        SectionHeaderView(title: "Weekly limits", subtitle: "Based on ghost targets", actionTitle: "Add") {
                            showAddLimit = true
                        }
                        if store.planLimits.isEmpty {
                            EmptyStateView(
                                message: "No limits yet. Create data or enable demo in Settings.",
                                actionTitle: "Create limit"
                            ) {
                                showAddLimit = true
                            }
                        } else {
                            ForEach(store.planLimits) { limit in
                                NavigationLink {
                                    PlanEditorView(limit: limit, onSave: { updated in
                                        store.updatePlanLimit(id: updated.id, value: updated.limit)
                                    }, onDelete: {
                                        store.deletePlanLimit(id: limit.id)
                                    })
                                } label: {
                                    GhostCard {
                                        HStack(spacing: Spacing.m) {
                                            Image(systemName: limit.icon)
                                                .foregroundStyle(Color.accentPrimary)
                                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                                Text(limit.name)
                                                    .textStyle(.body)
                                                    .foregroundStyle(Color.textOnSecondary)
                                                Text("Limit $\(limit.limit, specifier: "%.0f")")
                                                    .textStyle(.caption)
                                                    .foregroundStyle(Color.textOnSecondary)
                                            }
                                            Spacer(minLength: Spacing.s)
                                            StatusBadge(title: riskLabel(for: limit.risk))
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("plan_limit_\(limit.id)")
                            }
                        }
                    }
                    .padding(Spacing.l)
                }
                .navigationTitle("Plan")
                .sheet(isPresented: $showAddLimit) {
                    NavigationStack {
                        PlanEditorView(limit: PlanLimit(id: UUID().uuidString, name: "New limit", icon: "chart.bar", limit: 50, risk: .medium), onSave: { updated in
                            store.addPlanLimit(updated)
                        }, onDelete: nil)
                    }
                }
            }
        }
    }

    private func riskLabel(for risk: CategoryRisk) -> String {
        switch risk {
        case .low: return "Low risk"
        case .medium: return "Watch"
        case .high: return "High"
        }
    }
}

struct PlanEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var limit: PlanLimit
    let onSave: (PlanLimit) -> Void
    let onDelete: (() -> Void)?

    init(limit: PlanLimit, onSave: @escaping (PlanLimit) -> Void, onDelete: (() -> Void)?) {
        _limit = State(initialValue: limit)
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Text(limit.name)
                            .textStyle(.titleLarge)
                            .foregroundStyle(Color.textOnSecondary)
                        Text("Adjust weekly cap")
                            .textStyle(.caption)
                            .foregroundStyle(Color.textOnSecondary)
                        Slider(value: $limit.limit, in: 20...300, step: 5)
                            .tint(Color.accentPrimary)
                            .accessibilityIdentifier("plan_slider_\(limit.id)")
                        Stepper(value: $limit.limit, in: 20...300, step: 5) {
                            Text("$\(limit.limit, specifier: "%.0f")")
                                .textStyle(.body)
                                .foregroundStyle(Color.textOnSecondary)
                        }
                        .accessibilityIdentifier("plan_stepper_\(limit.id)")
                    }
                }

                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        Text("Hints")
                            .textStyle(.body)
                            .foregroundStyle(Color.textOnSecondary)
                        HStack(spacing: Spacing.s) {
                            StatusBadge(title: "Carry over")
                            StatusBadge(title: "Use caps")
                            StatusBadge(title: "Lock treats")
                        }
                    }
                }

                PrimaryButton(title: "Save limit") {
                    onSave(limit)
                    dismiss()
                }
                .accessibilityIdentifier("plan_save_\(limit.id)")
                if let onDelete {
                    Button(action: {
                        onDelete()
                        dismiss()
                    }) {
                        Text("Delete limit")
                            .textStyle(.button)
                            .foregroundStyle(Color.textOnSecondary)
                            .frame(height: LayoutConstants.buttonHeight)
                            .frame(maxWidth: .infinity)
                            .background(Color.surfaceTertiary)
                            .cornerRadius(LayoutConstants.pillCornerRadius)
                    }
                    .accessibilityIdentifier("plan_delete_\(limit.id)")
                }
            }
            .padding(Spacing.l)
        }
        .navigationTitle("Edit limit")
        .background(Color.surfacePrimary)
    }
}
