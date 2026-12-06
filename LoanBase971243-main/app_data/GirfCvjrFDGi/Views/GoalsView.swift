import SwiftUI

struct GoalsView: View {
    @ObservedObject var store: GhostDataStore
    @Environment(\.dismiss) private var dismiss
    @State private var pinnedGoalID: String?
    internal let inspection = Inspection<Self>()
    @State private var showAdd = false
    @State private var editingGoal: Goal?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.l) {
                    if goals.isEmpty {
                        EmptyStateView(
                            message: "No goals yet. Create data or enable demo in Settings.",
                            actionTitle: "Create goal"
                        ) {
                            showAdd = true
                        }
                    } else {
                        ForEach(goals) { goal in
                            GhostCard {
                                HStack(spacing: Spacing.l) {
                                    RingProgressView(progress: goal.progress, label: "")
                                    VStack(alignment: .leading, spacing: Spacing.s) {
                                        Text(goal.title)
                                            .textStyle(.titleMedium)
                                            .foregroundStyle(Color.textOnSecondary)
                                        Text("Target $\(goal.target, specifier: "%.0f")")
                                            .textStyle(.caption)
                                            .foregroundStyle(Color.textOnSecondary)
                                        Text("Reward: \(goal.reward)")
                                            .textStyle(.caption)
                                            .foregroundStyle(Color.textOnSecondary)
                                        Button(action: {
                                            pinnedGoalID = goal.id
                                        }) {
                                            Text(pinnedGoalID == goal.id ? "Pinned" : "Pin goal")
                                                .textStyle(.button)
                                                .foregroundStyle(Color.textOnAccent)
                                                .frame(height: LayoutConstants.buttonHeight)
                                                .frame(maxWidth: .infinity)
                                                .background(Color.accentPrimary)
                                                .cornerRadius(LayoutConstants.pillCornerRadius)
                                        }
                                        .accessibilityIdentifier("pin_goal_\(goal.id)")

                                        Button(action: {
                                            editingGoal = goal
                                        }) {
                                            Text("Edit goal")
                                                .textStyle(.button)
                                                .foregroundStyle(Color.textOnSecondary)
                                                .frame(height: LayoutConstants.buttonHeight)
                                                .frame(maxWidth: .infinity)
                                                .background(Color.surfaceTertiary)
                                                .cornerRadius(LayoutConstants.pillCornerRadius)
                                        }
                                        .accessibilityIdentifier("edit_goal_\(goal.id)")

                                        Button(action: {
                                            store.deleteGoal(id: goal.id)
                                        }) {
                                            Text("Delete goal")
                                                .textStyle(.button)
                                                .foregroundStyle(Color.textOnSecondary)
                                                .frame(height: LayoutConstants.buttonHeight)
                                                .frame(maxWidth: .infinity)
                                                .background(Color.surfaceTertiary)
                                                .cornerRadius(LayoutConstants.pillCornerRadius)
                                        }
                                        .accessibilityIdentifier("delete_goal_\(goal.id)")
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(Spacing.l)
            }
            .navigationTitle("Goals")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add") { showAdd = true }
                        .foregroundStyle(Color.textOnPrimary)
                        .accessibilityIdentifier("goals_add")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.textOnPrimary)
                        .accessibilityIdentifier("goals_done")
                }
            }
            .background(Color.surfacePrimary)
        }
        .onReceive(inspection.notice) { inspection.visit(self, $0) }
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                GoalEditorView { goal in
                    store.addGoal(goal)
                }
            }
        }
        .sheet(item: $editingGoal) { goal in
            NavigationStack {
                GoalEditorView(existing: goal) { updated in
                    store.updateGoal(updated)
                }
            }
        }
    }

    private var goals: [Goal] {
        store.summaryState.data?.goals ?? []
    }
}
