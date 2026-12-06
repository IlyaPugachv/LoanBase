import SwiftUI

struct TimelineView: View {
    @ObservedObject var store: GhostDataStore
    @State private var query = ""
    @FocusState private var searchFocused: Bool
    @State private var filter: TimelineImpact?
    @State private var selectedEvent: TimelineEvent?
    @State private var showAdd = false

    var body: some View {
        ZStack {
            Color.surfacePrimary
                .ignoresSafeArea()

            switch store.timelineState {
            case .loading:
                LoadingStateView(message: "Building your timeline")
            case .failed(let message):
                ErrorStateView(message: message) {
                    Task { await store.loadAll(demoEnabled: UserDefaults.standard.bool(forKey: "demoDataEnabled")) }
                }
            case .loaded(let payload):
                timeline(payload.events)
                    .sheet(item: $selectedEvent) { event in
                        TimelineEventDetailView(
                            event: event,
                            onSave: store.updateTimelineEvent,
                            onDelete: { store.deleteTimelineEvent(id: event.id) }
                        )
                    }
                    .sheet(isPresented: $showAdd) {
                        NavigationStack {
                            TimelineEventEditorView(onSave: store.addTimelineEvent)
                        }
                    }
            }
        }
        .onChange(of: store.demoEnabled) {
            clearFilters()
        }
    }

    private func timeline(_ events: [TimelineEvent]) -> some View {
        let matches = filteredEvents(events)
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.m) {
                if events.isEmpty {
                    EmptyStateView(
                        message: "No events yet. Create an event or enable demo data in Settings.",
                        actionTitle: "Create event"
                    ) {
                        showAdd = true
                    }
                } else {
                    searchField
                    filterChips
                    summary(for: matches)

                    if matches.isEmpty {
                        EmptyStateView(message: "No matching events", actionTitle: "Clear filters", action: clearFilters)
                    } else {
                        LazyVStack(spacing: Spacing.l) {
                            ForEach(matches) { event in
                                Button {
                                    searchFocused = false
                                    selectedEvent = event
                                } label: {
                                    TimelineRowView(event: event)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("timeline_event_\(event.id)")
                            }
                        }
                    }
                }
            }
            .padding(Spacing.l)
        }
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: events.isEmpty) { _, isEmpty in
            if isEmpty { clearFilters() }
        }
        .navigationTitle("Timeline")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add") {
                    searchFocused = false
                    showAdd = true
                }
                .accessibilityIdentifier("section_header_action_Timeline")
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "magnifyingglass")
                .accessibilityHidden(true)
            TextField(
                "Search title or category",
                text: $query,
                prompt: Text("Search title or category").foregroundColor(.textOnSecondary.opacity(0.68))
            )
                .focused($searchFocused)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .onSubmit { searchFocused = false }
                .accessibilityIdentifier("timeline_search")
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.leading, Spacing.l)
        .padding(.trailing, Spacing.xs)
        .frame(minHeight: LayoutConstants.buttonHeight)
        .foregroundStyle(Color.textOnSecondary)
        .background(Color.surfaceSecondary, in: Capsule())
    }

    private func summary(for matches: [TimelineEvent]) -> some View {
        let total = matches.reduce(0) { $0 + $1.amount }
        return GhostCard {
            HStack(spacing: Spacing.s) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(matches.count == 1 ? "1 event" : "\(matches.count) events")
                        .textStyle(.caption)
                    Text("$\(total, specifier: "%.2f")")
                        .textStyle(.titleLarge)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("timeline_summary")
                Spacer(minLength: 0)
                if !matches.isEmpty && (filter != nil || !query.isEmpty) {
                    Button("Clear filters", action: clearFilters)
                        .font(TextStyle.chip.font)
                        .frame(minHeight: 44)
                        .accessibilityIdentifier("timeline_clear_filters")
                }
            }
            .foregroundStyle(Color.textOnSecondary)
        }
    }

    private func clearFilters() {
        query = ""
        filter = nil
        searchFocused = false
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.s) {
                FilterChip(title: "All", isSelected: filter == nil) {
                    filter = nil
                }
                FilterChip(title: "Ahead", isSelected: filter == .positive) {
                    filter = .positive
                }
                FilterChip(title: "On track", isSelected: filter == .neutral) {
                    filter = .neutral
                }
                FilterChip(title: "Over", isSelected: filter == .negative) {
                    filter = .negative
                }
            }
        }
    }

    private func filteredEvents(_ events: [TimelineEvent]) -> [TimelineEvent] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard filter != nil || !term.isEmpty else { return events }
        return events.filter { event in
            if let filter, event.impact != filter { return false }
            return term.isEmpty || event.title.localizedCaseInsensitiveContains(term)
                || event.category.localizedCaseInsensitiveContains(term)
        }
    }
}

struct TimelineEventDetailView: View {
    let event: TimelineEvent
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false
    let onSave: (TimelineEvent) -> Void
    let onDelete: () -> Void

    var body: some View {
        NavigationStack {
            if isEditing {
                TimelineEventEditorView(existing: event, onSave: onSave)
            } else {
                details
            }
        }
    }

    private var details: some View {
        ScrollView {
            VStack(spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Text(event.title)
                            .textStyle(.titleLarge)
                            .foregroundStyle(Color.textOnSecondary)
                        Text(event.category)
                            .textStyle(.caption)
                            .foregroundStyle(Color.textOnSecondary)
                        MetricRow(title: "Amount", value: String(format: "$%.2f", locale: .current, event.amount))
                        MetricRow(title: "Time", value: formattedTime)
                    }
                }
                PrimaryButton(title: "Close") {
                    dismiss()
                }
                .accessibilityIdentifier("timeline_detail_close")
                Button(action: {
                    isEditing = true
                }) {
                    Text("Edit event")
                        .textStyle(.button)
                        .foregroundStyle(Color.textOnSecondary)
                        .frame(height: LayoutConstants.buttonHeight)
                        .frame(maxWidth: .infinity)
                        .background(Color.surfaceTertiary)
                        .cornerRadius(LayoutConstants.pillCornerRadius)
                }
                .accessibilityIdentifier("timeline_detail_edit")
                Button(action: {
                    onDelete()
                    dismiss()
                }) {
                    Text("Delete event")
                        .textStyle(.button)
                        .foregroundStyle(Color.textOnSecondary)
                        .frame(height: LayoutConstants.buttonHeight)
                        .frame(maxWidth: .infinity)
                        .background(Color.surfaceTertiary)
                        .cornerRadius(LayoutConstants.pillCornerRadius)
                }
                .accessibilityIdentifier("timeline_detail_delete")
            }
            .padding(Spacing.l)
        }
        .navigationTitle("Event")
        .background(Color.surfacePrimary)
    }

    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: event.time)
    }
}
