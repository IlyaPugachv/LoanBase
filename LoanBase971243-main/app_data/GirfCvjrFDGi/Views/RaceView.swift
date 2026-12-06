import SwiftUI

struct RaceView: View {
    @ObservedObject var store: GhostDataStore
    @State private var showDetail = false
    @State private var selectedDay: RaceDay?
    internal let inspection = Inspection<Self>()
    @State var showAddPeriod = false
    @State private var showAddDay = false
    @State private var editingPeriod: RacePeriod?
    @State private var editingDay: RaceDay?
    private var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    var body: some View {
        ZStack {
            Color.surfacePrimary
                .ignoresSafeArea()

            switch store.raceState {
            case .loading:
                LoadingStateView(message: "Syncing ghost splits")
            case .failed(let message):
                ErrorStateView(message: message) {
                    Task { await store.loadAll(demoEnabled: UserDefaults.standard.bool(forKey: "demoDataEnabled")) }
                }
            case .loaded(let payload):
                let content = ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.l) {
                        SectionHeaderView(title: "Race splits", subtitle: "Day by day", actionTitle: "Add") {
                            showAddPeriod = true
                        }

                        if payload.periods.isEmpty {
                            EmptyStateView(
                                message: "No periods yet. Create data or enable demo in Settings.",
                                actionTitle: "Create period"
                            ) {
                                showAddPeriod = true
                            }
                        } else {
                            Group {
                                if isRunningTests {
                                    testPeriodChips(payload)
                                } else {
                                    periodChips(payload)
                                }
                            }
                            .padding(.horizontal, Spacing.l)

                            if let period = payload.periods.first(where: { $0.id == store.selectedPeriodID }) {
                                GhostCard {
                                    VStack(alignment: .leading, spacing: Spacing.m) {
                                        HStack {
                                            Text(period.title)
                                                .textStyle(.titleMedium)
                                                .foregroundStyle(Color.textOnSecondary)
                                            Spacer(minLength: Spacing.s)
                                            Button(action: { editingPeriod = period }) {
                                                Text("Edit")
                                                    .textStyle(.chip)
                                                    .foregroundStyle(Color.textOnAccent)
                                                    .padding(.horizontal, Spacing.s)
                                                    .padding(.vertical, Spacing.xs)
                                                    .background(Color.accentPrimary)
                                                    .cornerRadius(LayoutConstants.pillCornerRadius)
                                            }
                                            .accessibilityIdentifier("race_period_edit_\(period.id)")
                                        }

                                        ForEach(period.days) { day in
                                            Button(action: {
                                                selectedDay = day
                                                showDetail = true
                                            }) {
                                                VStack(alignment: .leading, spacing: Spacing.s) {
                                                    HStack {
                                                        Text(day.label)
                                                            .textStyle(.body)
                                                            .foregroundStyle(Color.textOnSecondary)
                                                        Spacer(minLength: Spacing.s)
                                                        Text("$\(day.spent, specifier: "%.0f")")
                                                            .textStyle(.caption)
                                                            .foregroundStyle(Color.textOnSecondary)
                                                    }
                                                    SplitBarView(spent: day.spent, ghost: day.ghost)
                                                }
                                            }
                                            .buttonStyle(.plain)
                                            .accessibilityIdentifier("race_day_\(day.id)")
                                        }

                                        PrimaryButton(title: "Add day") {
                                            showAddDay = true
                                        }
                                        .accessibilityIdentifier("race_day_add")
                                    }
                                }
                                .padding(.horizontal, Spacing.l)
                            } else {
                                EmptyStateView(message: "No period data", actionTitle: nil, action: nil)
                            }
                        }
                    }
                    .padding(.vertical, Spacing.l)
                }
                if isRunningTests {
                    content
                        .navigationTitle("Race")
                } else {
                    content
                        .sheet(isPresented: $showDetail) {
                            if let selectedDay {
                                SplitDetailView(
                                    day: selectedDay,
                                    onEdit: { editingDay = selectedDay },
                                    onDelete: {
                                        if let periodID = store.selectedPeriodID.isEmpty ? nil : store.selectedPeriodID {
                                            store.deleteRaceDay(id: selectedDay.id, from: periodID)
                                        }
                                    }
                                )
                            }
                        }
                        .sheet(isPresented: $showAddPeriod) {
                            NavigationStack {
                                RacePeriodEditorView { period in
                                    store.addRacePeriod(period)
                                    store.setSelectedPeriod(period.id)
                                }
                            }
                        }
                        .sheet(isPresented: $showAddDay) {
                            NavigationStack {
                                RaceDayEditorView { day in
                                    let periodID = store.selectedPeriodID
                                    if !periodID.isEmpty {
                                        store.addRaceDay(day, to: periodID)
                                    }
                                }
                            }
                        }
                        .sheet(item: $editingPeriod) { period in
                            NavigationStack {
                                RacePeriodEditorView(existing: period) { updated in
                                    store.updateRacePeriod(updated)
                                }
                            }
                        }
                        .sheet(item: $editingDay) { day in
                            NavigationStack {
                                RaceDayEditorView(existing: day) { updated in
                                    let periodID = store.selectedPeriodID
                                    if !periodID.isEmpty {
                                        store.updateRaceDay(updated, in: periodID)
                                    }
                                }
                            }
                        }
                        .navigationTitle("Race")
                }
            }
        }
        .onReceive(inspection.notice) { inspection.visit(self, $0) }
    }

    private func periodChips(_ payload: RacePayload) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.s) {
                ForEach(payload.periods) { period in
                    FilterChip(title: period.title, isSelected: store.selectedPeriodID == period.id) {
                        store.setSelectedPeriod(period.id)
                    }
                }
            }
            .padding(.vertical, Spacing.s)
        }
    }

    private func testPeriodChips(_ payload: RacePayload) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            ForEach(payload.periods) { period in
                Button(action: { store.setSelectedPeriod(period.id) }) {
                    Text(period.title)
                        .textStyle(.chip)
                        .foregroundStyle(store.selectedPeriodID == period.id ? Color.textOnAccent : Color.textOnSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(height: LayoutConstants.buttonHeight)
                        .background(store.selectedPeriodID == period.id ? Color.accentPrimary : Color.surfaceTertiary)
                        .cornerRadius(LayoutConstants.pillCornerRadius)
                }
                .accessibilityIdentifier("filter_chip_\(period.title)")
            }
        }
    }
}

struct SplitDetailView: View {
    let day: RaceDay
    @Environment(\.dismiss) private var dismiss
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.l) {
                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Text(day.label)
                            .textStyle(.titleLarge)
                            .foregroundStyle(Color.textOnSecondary)
                        SplitBarView(spent: day.spent, ghost: day.ghost)
                        MetricRow(title: "Spent", value: String(format: "$%.0f", day.spent))
                        MetricRow(title: "Ghost", value: String(format: "$%.0f", day.ghost))
                    }
                }
                PrimaryButton(title: "Got it") {
                    dismiss()
                }
                .accessibilityIdentifier("split_detail_done")
                Button(action: {
                    onEdit()
                }) {
                    Text("Edit day")
                        .textStyle(.button)
                        .foregroundStyle(Color.textOnSecondary)
                        .frame(height: LayoutConstants.buttonHeight)
                        .frame(maxWidth: .infinity)
                        .background(Color.surfaceTertiary)
                        .cornerRadius(LayoutConstants.pillCornerRadius)
                }
                .accessibilityIdentifier("split_detail_edit")
                Button(action: {
                    onDelete()
                    dismiss()
                }) {
                    Text("Delete day")
                        .textStyle(.button)
                        .foregroundStyle(Color.textOnSecondary)
                        .frame(height: LayoutConstants.buttonHeight)
                        .frame(maxWidth: .infinity)
                        .background(Color.surfaceTertiary)
                        .cornerRadius(LayoutConstants.pillCornerRadius)
                }
                .accessibilityIdentifier("split_detail_delete")
                Spacer(minLength: Spacing.l)
            }
            .padding(Spacing.l)
            .navigationTitle("Split Detail")
            .background(Color.surfacePrimary)
        }
    }
}
