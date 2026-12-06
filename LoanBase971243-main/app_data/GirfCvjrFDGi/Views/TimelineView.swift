import SwiftUI

struct TimelineView: View {
    @ObservedObject var store: GhostDataStore
    @State private var filter: TimelineImpact? = nil
    @State private var selectedEvent: TimelineEvent?
    @State private var showDetail = false
    @State private var showAdd = false
    @State private var editingEvent: TimelineEvent?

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
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.l) {
                        SectionHeaderView(title: "Timeline", subtitle: "Moments that matter", actionTitle: "Add") {
                            showAdd = true
                        }
                        if payload.events.isEmpty {
                            EmptyStateView(
                                message: "No events yet. Create data or enable demo in Settings.",
                                actionTitle: "Create event"
                            ) {
                                showAdd = true
                            }
                        } else {
                            filterChips
                                .padding(.horizontal, Spacing.l)

                            VStack(spacing: Spacing.l) {
                                ForEach(filteredEvents(payload.events)) { event in
                                    Button(action: {
                                        selectedEvent = event
                                        showDetail = true
                                    }) {
                                        TimelineRowView(event: event)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityIdentifier("timeline_event_\(event.id)")
                                }
                            }
                            .padding(.horizontal, Spacing.l)
                        }
                    }
                    .padding(.vertical, Spacing.l)
                }
                .sheet(isPresented: $showDetail) {
                    if let selectedEvent {
                        TimelineEventDetailView(
                            event: selectedEvent,
                            onEdit: { editingEvent = selectedEvent },
                            onDelete: { store.deleteTimelineEvent(id: selectedEvent.id) }
                        )
                    }
                }
                .sheet(isPresented: $showAdd) {
                    NavigationStack {
                        TimelineEventEditorView { event in
                            store.addTimelineEvent(event)
                        }
                    }
                }
                .sheet(item: $editingEvent) { event in
                    NavigationStack {
                        TimelineEventEditorView(existing: event) { updated in
                            store.updateTimelineEvent(updated)
                        }
                    }
                }
                .navigationTitle("Timeline")
            }
        }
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
            .padding(.vertical, Spacing.s)
        }
    }

    private func filteredEvents(_ events: [TimelineEvent]) -> [TimelineEvent] {
        guard let filter else { return events }
        return events.filter { $0.impact == filter }
    }
}

struct TimelineEventDetailView: View {
    let event: TimelineEvent
    @Environment(\.dismiss) private var dismiss
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Text(event.title)
                            .textStyle(.titleLarge)
                            .foregroundStyle(Color.textOnSecondary)
                        Text(event.category)
                            .textStyle(.caption)
                            .foregroundStyle(Color.textOnSecondary)
                        MetricRow(title: "Amount", value: String(format: "$%.2f", event.amount))
                        MetricRow(title: "Time", value: formattedTime)
                    }
                }
                PrimaryButton(title: "Close") {
                    dismiss()
                }
                .accessibilityIdentifier("timeline_detail_close")
                Button(action: {
                    onEdit()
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
                Spacer(minLength: Spacing.l)
            }
            .padding(Spacing.l)
            .navigationTitle("Event")
            .background(Color.surfacePrimary)
        }
    }

    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: event.time)
    }
}
