import SwiftUI

struct TimelineEventEditorView: View {
    @Environment(\.dismiss) private var dismiss
    let existing: TimelineEvent?
    let onSave: (TimelineEvent) -> Void

    @State private var title: String = ""
    @State private var category: String = ""
    @State private var amount: String = ""
    @State private var time: Date = Date()
    @State private var impact: TimelineImpact = .neutral

    init(existing: TimelineEvent? = nil, onSave: @escaping (TimelineEvent) -> Void) {
        self.existing = existing
        self.onSave = onSave
        _title = State(initialValue: existing?.title ?? "")
        _category = State(initialValue: existing?.category ?? "")
        _amount = State(initialValue: existing.map { String(format: "%.2f", $0.amount) } ?? "")
        _time = State(initialValue: existing?.time ?? Date())
        _impact = State(initialValue: existing?.impact ?? .neutral)
    }

    private var parsedAmount: Double? {
        let normalized = amount.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value.isFinite else { return nil }
        return value
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        FormField(title: "Title", placeholder: "Coffee run", text: $title)
                        FormField(title: "Category", placeholder: "Food", text: $category)
                        FormField(title: "Amount ($)", placeholder: "5.50", text: $amount)
                            .keyboardType(.numbersAndPunctuation)
                        if !amount.isEmpty && parsedAmount == nil {
                            Text("Enter a valid amount, such as 12.50 or 12,50.")
                                .textStyle(.caption)
                                .foregroundStyle(Color.warning)
                        }

                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text("Time")
                                .textStyle(.caption)
                                .foregroundStyle(Color.textOnSecondary)
                            DatePicker("", selection: $time, displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(.compact)
                                .tint(Color.accentColor)
                                .foregroundStyle(Color.textOnSecondary)
                        }

                        VStack(alignment: .leading, spacing: Spacing.xs) {
                            Text("Impact")
                                .textStyle(.caption)
                                .foregroundStyle(Color.textOnSecondary)
                            Picker("Impact", selection: $impact) {
                                ForEach(TimelineImpact.allCases) { value in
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

                PrimaryButton(title: existing == nil ? "Create event" : "Save changes") {
                    guard let parsedAmount else { return }
                    let event = TimelineEvent(
                        id: existing?.id ?? UUID().uuidString,
                        title: title.isEmpty ? "Untitled" : title,
                        category: category.isEmpty ? "General" : category,
                        amount: parsedAmount,
                        time: time,
                        impact: impact
                    )
                    onSave(event)
                    dismiss()
                }
                .disabled(parsedAmount == nil)
                .opacity(parsedAmount == nil ? 0.6 : 1)
                .accessibilityIdentifier(existing == nil ? "timeline_create" : "timeline_save")
            }
            .padding(Spacing.l)
        }
        .navigationTitle(existing == nil ? "New event" : "Edit event")
        .background(Color.surfacePrimary)
    }
}

#Preview {
    NavigationStack {
        TimelineEventEditorView(existing: TimelineEvent(id: "t1", title: "Coffee", category: "Food", amount: 5.5, time: Date(), impact: .negative)) { _ in }
    }
}
