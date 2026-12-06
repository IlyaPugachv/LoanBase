import SwiftUI

struct ActionStepEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let existing: ActionStep?
    let onSave: (ActionStep) -> Void

    @State private var title: String = ""
    @State private var detail: String = ""
    @State private var completed: Bool = false

    init(existing: ActionStep? = nil, onSave: @escaping (ActionStep) -> Void) {
        self.existing = existing
        self.onSave = onSave
        _title = State(initialValue: existing?.title ?? "")
        _detail = State(initialValue: existing?.detail ?? "")
        _completed = State(initialValue: existing?.completed ?? false)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        FormField(title: "Title", placeholder: "Cook at home", text: $title)
                        FormField(title: "Detail", placeholder: "Plan two dinners", text: $detail)
                        Toggle(isOn: $completed) {
                            Text("Completed")
                                .textStyle(.body)
                                .foregroundStyle(Color.textOnSecondary)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Color.accentPrimary))
                    }
                }

                PrimaryButton(title: existing == nil ? "Create action" : "Save changes") {
                    let action = ActionStep(
                        id: existing?.id ?? UUID().uuidString,
                        title: title.isEmpty ? "Untitled" : title,
                        detail: detail.isEmpty ? "Add detail" : detail,
                        completed: completed
                    )
                    onSave(action)
                    dismiss()
                }
                .accessibilityIdentifier(existing == nil ? "action_create" : "action_save")
            }
            .padding(Spacing.l)
        }
        .navigationTitle(existing == nil ? "New action" : "Edit action")
        .background(Color.surfacePrimary)
    }
}

#Preview {
    NavigationStack {
        ActionStepEditorView(existing: ActionStep(id: "a1", title: "Cook at home", detail: "Plan two dinners", completed: true)) { _ in }
    }
}
