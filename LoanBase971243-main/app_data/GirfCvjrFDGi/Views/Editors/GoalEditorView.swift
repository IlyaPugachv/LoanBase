import SwiftUI

struct GoalEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let existing: Goal?
    let onSave: (Goal) -> Void

    @State private var title: String = ""
    @State private var target: String = ""
    @State private var progress: Double = 0
    @State private var reward: String = ""

    init(existing: Goal? = nil, onSave: @escaping (Goal) -> Void) {
        self.existing = existing
        self.onSave = onSave
        _title = State(initialValue: existing?.title ?? "")
        _target = State(initialValue: existing.map { String(format: "%.0f", $0.target) } ?? "")
        _progress = State(initialValue: existing?.progress ?? 0)
        _reward = State(initialValue: existing?.reward ?? "")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        FormField(title: "Title", placeholder: "Grocery discipline", text: $title)
                        FormField(title: "Target ($)", placeholder: "600", text: $target)
                        FormField(title: "Reward", placeholder: "Weekend treat", text: $reward)

                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text("Progress")
                                .textStyle(.caption)
                                .foregroundStyle(Color.textOnSecondary)
                            Slider(value: $progress, in: 0...1, step: 0.05)
                                .tint(Color.accentPrimary)
                            Text("\(Int(progress * 100))%")
                                .textStyle(.caption)
                                .foregroundStyle(Color.textOnSecondary)
                        }
                    }
                }

                PrimaryButton(title: existing == nil ? "Create goal" : "Save changes") {
                    let goal = Goal(
                        id: existing?.id ?? UUID().uuidString,
                        title: title.isEmpty ? "Untitled" : title,
                        target: Double(target) ?? 0,
                        progress: progress,
                        reward: reward.isEmpty ? "Personal win" : reward
                    )
                    onSave(goal)
                    dismiss()
                }
                .accessibilityIdentifier(existing == nil ? "goal_create" : "goal_save")
            }
            .padding(Spacing.l)
        }
        .navigationTitle(existing == nil ? "New goal" : "Edit goal")
        .background(Color.surfacePrimary)
    }
}

#Preview {
    NavigationStack {
        GoalEditorView(existing: Goal(id: "g1", title: "No impulse buys", target: 400, progress: 0.4, reward: "Movie night")) { _ in }
    }
}
