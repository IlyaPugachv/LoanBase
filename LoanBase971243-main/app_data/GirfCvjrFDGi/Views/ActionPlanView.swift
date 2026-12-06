import SwiftUI

struct ActionPlanView: View {
    @ObservedObject var store: GhostDataStore
    @Environment(\.dismiss) private var dismiss
    @State private var steps: [ActionStepState]
    internal let inspection = Inspection<Self>()
    @State private var showAdd = false
    @State private var editingStep: ActionStep?

    init(store: GhostDataStore) {
        self.store = store
        let actions = store.summaryState.data?.actions ?? []
        _steps = State(initialValue: actions.map { ActionStepState(id: $0.id, title: $0.title, detail: $0.detail, completed: $0.completed) })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    actionsCard
                    completionCard
                }
                .padding(Spacing.l)
            }
            .navigationTitle("Action Plan")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add") { showAdd = true }
                        .foregroundStyle(Color.textOnPrimary)
                        .accessibilityIdentifier("action_add")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.textOnPrimary)
                        .accessibilityIdentifier("action_plan_done")
                }
            }
            .background(Color.surfacePrimary)
        }
        .onReceive(inspection.notice) { inspection.visit(self, $0) }
        .onChange(of: steps) { _, newValue in
            for step in newValue {
                store.toggleActionCompleted(id: step.id, completed: step.completed)
            }
        }
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                ActionStepEditorView { action in
                    store.addAction(action)
                    steps.append(ActionStepState(id: action.id, title: action.title, detail: action.detail, completed: action.completed))
                }
            }
        }
        .sheet(item: $editingStep) { step in
            NavigationStack {
                ActionStepEditorView(existing: step) { updated in
                    store.updateAction(updated)
                    if let index = steps.firstIndex(where: { $0.id == updated.id }) {
                        steps[index] = ActionStepState(id: updated.id, title: updated.title, detail: updated.detail, completed: updated.completed)
                    }
                }
            }
        }
    }

    private var progress: Double {
        guard !steps.isEmpty else { return 0 }
        let completed = steps.filter { $0.completed }.count
        return Double(completed) / Double(steps.count)
    }

    private var actionsCard: some View {
        GhostCard {
            VStack(alignment: .leading, spacing: Spacing.m) {
                Text("Action plan")
                    .textStyle(.titleMedium)
                    .foregroundStyle(Color.textOnSecondary)
                if steps.isEmpty {
                    Text("No actions yet. Create data or enable demo in Settings.")
                        .textStyle(.body)
                        .foregroundStyle(Color.textOnSecondary)
                } else {
                    ForEach($steps) { $step in
                        actionRow($step)
                    }
                }
            }
        }
    }

    private var completionCard: some View {
        GhostCard {
            VStack(alignment: .leading, spacing: Spacing.s) {
                Text("Completion")
                    .textStyle(.body)
                    .foregroundStyle(Color.textOnSecondary)
                ProgressView(value: progress)
                    .tint(Color.accentPrimary)
                Text("\(Int(progress * 100))% done")
                    .textStyle(.caption)
                    .foregroundStyle(Color.textOnSecondary)
            }
        }
    }

    private func actionRow(_ step: Binding<ActionStepState>) -> some View {
        let stepValue = step.wrappedValue
        return VStack(alignment: .leading, spacing: Spacing.s) {
            Toggle(isOn: step.completed) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(stepValue.title)
                        .textStyle(.body)
                        .foregroundStyle(Color.textOnSecondary)
                    Text(stepValue.detail)
                        .textStyle(.caption)
                        .foregroundStyle(Color.textOnSecondary)
                }
            }
            .toggleStyle(SwitchToggleStyle(tint: Color.accentPrimary))
            .accessibilityIdentifier("action_step_\(stepValue.id)")

            Button(action: {
                editingStep = ActionStep(id: stepValue.id, title: stepValue.title, detail: stepValue.detail, completed: stepValue.completed)
            }) {
                Text("Edit action")
                    .textStyle(.button)
                    .foregroundStyle(Color.textOnSecondary)
                    .frame(height: LayoutConstants.buttonHeight)
                    .frame(maxWidth: .infinity)
                    .background(Color.surfaceTertiary)
                    .cornerRadius(LayoutConstants.pillCornerRadius)
            }
            .accessibilityIdentifier("action_edit_\(stepValue.id)")

            Button(action: {
                store.deleteAction(id: stepValue.id)
                steps.removeAll { $0.id == stepValue.id }
            }) {
                Text("Delete action")
                    .textStyle(.button)
                    .foregroundStyle(Color.textOnSecondary)
                    .frame(height: LayoutConstants.buttonHeight)
                    .frame(maxWidth: .infinity)
                    .background(Color.surfaceTertiary)
                    .cornerRadius(LayoutConstants.pillCornerRadius)
            }
            .accessibilityIdentifier("action_delete_\(stepValue.id)")
        }
    }
}

struct ActionStepState: Identifiable, Equatable {
    let id: String
    let title: String
    let detail: String
    var completed: Bool
}
