import SwiftUI

struct RacePeriodEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let existing: RacePeriod?
    let onSave: (RacePeriod) -> Void

    @State private var title: String = ""

    init(existing: RacePeriod? = nil, onSave: @escaping (RacePeriod) -> Void) {
        self.existing = existing
        self.onSave = onSave
        _title = State(initialValue: existing?.title ?? "")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                GhostCard {
                    FormField(title: "Period title", placeholder: "January", text: $title)
                }

                PrimaryButton(title: existing == nil ? "Create period" : "Save changes") {
                    let period = RacePeriod(
                        id: existing?.id ?? UUID().uuidString,
                        title: title.isEmpty ? "Untitled period" : title,
                        days: existing?.days ?? []
                    )
                    onSave(period)
                    dismiss()
                }
                .accessibilityIdentifier(existing == nil ? "race_period_create" : "race_period_save")
            }
            .padding(Spacing.l)
        }
        .navigationTitle(existing == nil ? "New period" : "Edit period")
        .background(Color.surfacePrimary)
    }
}

struct RaceDayEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let existing: RaceDay?
    let onSave: (RaceDay) -> Void

    @State private var label: String = ""
    @State private var spent: String = ""
    @State private var ghost: String = ""

    init(existing: RaceDay? = nil, onSave: @escaping (RaceDay) -> Void) {
        self.existing = existing
        self.onSave = onSave
        _label = State(initialValue: existing?.label ?? "")
        _spent = State(initialValue: existing.map { String(format: "%.0f", $0.spent) } ?? "")
        _ghost = State(initialValue: existing.map { String(format: "%.0f", $0.ghost) } ?? "")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        FormField(title: "Label", placeholder: "Mon", text: $label)
                        FormField(title: "Spent ($)", placeholder: "42", text: $spent)
                        FormField(title: "Ghost ($)", placeholder: "50", text: $ghost)
                    }
                }

                PrimaryButton(title: existing == nil ? "Create day" : "Save changes") {
                    let day = RaceDay(
                        id: existing?.id ?? UUID().uuidString,
                        label: label.isEmpty ? "Day" : label,
                        spent: Double(spent) ?? 0,
                        ghost: Double(ghost) ?? 0
                    )
                    onSave(day)
                    dismiss()
                }
                .accessibilityIdentifier(existing == nil ? "race_day_create" : "race_day_save")
            }
            .padding(Spacing.l)
        }
        .navigationTitle(existing == nil ? "New day" : "Edit day")
        .background(Color.surfacePrimary)
    }
}

#Preview {
    NavigationStack {
        RacePeriodEditorView(existing: RacePeriod(id: "p1", title: "January", days: [])) { _ in }
    }
}
