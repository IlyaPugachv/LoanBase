import Foundation
import SwiftUI
import Combine

@MainActor
final class GhostDataStore: ObservableObject {
    @Published private(set) var summaryState: LoadState<SummaryPayload> = .loading
    @Published private(set) var raceState: LoadState<RacePayload> = .loading
    @Published private(set) var timelineState: LoadState<TimelinePayload> = .loading
    @Published private(set) var ghostReferenceState: LoadState<SummaryPayload> = .loading
    @Published var planLimits: [PlanLimit] = []
    @Published var selectedPeriodID: String = "week"
    @Published var demoEnabled: Bool = false {
        didSet { UserDefaults.standard.set(demoEnabled, forKey: demoDefaultsKey) }
    }

    private let dataService = RemoteDataService()
    private let userDataService = UserDataService()
    private var userData = UserData(categories: [], goals: [], actions: [], timelineEvents: [], racePeriods: [], planLimits: [], selectedPeriodID: nil)
    private let demoDefaultsKey = "demoDataEnabled"

    init() {
        demoEnabled = UserDefaults.standard.bool(forKey: demoDefaultsKey)
    }

    func loadAll(demoEnabled: Bool) async {
        self.demoEnabled = demoEnabled
        if demoEnabled {
            async let summary = dataService.loadSummary(demoEnabled: demoEnabled)
            async let race = dataService.loadRace(demoEnabled: demoEnabled)
            async let timeline = dataService.loadTimeline(demoEnabled: demoEnabled)

            let summaryResult = await summary
            let raceResult = await race
            let timelineResult = await timeline

            guard self.demoEnabled else { return }
            apply(summaryResult, to: &summaryState)
            apply(raceResult, to: &raceState)
            apply(timelineResult, to: &timelineState)
            ghostReferenceState = summaryState
            if let periods = raceState.data?.periods,
               !periods.contains(where: { $0.id == selectedPeriodID }) {
                selectedPeriodID = periods.first?.id ?? ""
            }

            if case let .loaded(payload) = summaryState {
                planLimits = payload.categories.map {
                    PlanLimit(id: $0.id, name: $0.name, icon: $0.icon, limit: $0.ghost, risk: $0.risk)
                }
            }
        } else {
            userData = userDataService.load()
            applyLocalData()
            let ghostResult = await dataService.loadSummary(demoEnabled: false)
            guard !self.demoEnabled else { return }
            apply(ghostResult, to: &ghostReferenceState)
        }
    }

    func updatePlanLimit(id: String, value: Double) {
        guard let index = planLimits.firstIndex(where: { $0.id == id }) else { return }
        planLimits[index].limit = value
        updateUserDataIfNeeded { data in
            if let dataIndex = data.planLimits.firstIndex(where: { $0.id == id }) {
                data.planLimits[dataIndex].limit = value
            }
        }
    }

    func addPlanLimit(_ limit: PlanLimit) {
        planLimits.append(limit)
        updateUserDataIfNeeded { data in
            data.planLimits.append(limit)
        }
    }

    func deletePlanLimit(id: String) {
        planLimits.removeAll { $0.id == id }
        updateUserDataIfNeeded { data in
            data.planLimits.removeAll { $0.id == id }
        }
    }

    func addCategory(_ category: Category) {
        updateUserDataIfNeeded { data in
            data.categories.append(category)
        }
    }

    func updateCategory(_ category: Category) {
        updateUserDataIfNeeded { data in
            guard let index = data.categories.firstIndex(where: { $0.id == category.id }) else { return }
            data.categories[index] = category
        }
    }

    func deleteCategory(id: String) {
        updateUserDataIfNeeded { data in
            data.categories.removeAll { $0.id == id }
        }
    }

    func addGoal(_ goal: Goal) {
        updateUserDataIfNeeded { data in
            data.goals.append(goal)
        }
    }

    func updateGoal(_ goal: Goal) {
        updateUserDataIfNeeded { data in
            guard let index = data.goals.firstIndex(where: { $0.id == goal.id }) else { return }
            data.goals[index] = goal
        }
    }

    func deleteGoal(id: String) {
        updateUserDataIfNeeded { data in
            data.goals.removeAll { $0.id == id }
        }
    }

    func addAction(_ action: ActionStep) {
        updateUserDataIfNeeded { data in
            data.actions.append(action)
        }
    }

    func updateAction(_ action: ActionStep) {
        updateUserDataIfNeeded { data in
            guard let index = data.actions.firstIndex(where: { $0.id == action.id }) else { return }
            data.actions[index] = action
        }
    }

    func toggleActionCompleted(id: String, completed: Bool) {
        updateUserDataIfNeeded { data in
            guard let index = data.actions.firstIndex(where: { $0.id == id }) else { return }
            data.actions[index] = ActionStep(id: id, title: data.actions[index].title, detail: data.actions[index].detail, completed: completed)
        }
    }

    func deleteAction(id: String) {
        updateUserDataIfNeeded { data in
            data.actions.removeAll { $0.id == id }
        }
    }

    func addTimelineEvent(_ event: TimelineEvent) {
        updateUserDataIfNeeded { data in
            data.timelineEvents.append(event)
        }
    }

    func updateTimelineEvent(_ event: TimelineEvent) {
        modifyTimelineEvents { events in
            guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
            events[index] = event
        }
    }

    func deleteTimelineEvent(id: String) {
        modifyTimelineEvents { events in
            events.removeAll { $0.id == id }
        }
    }

    private func modifyTimelineEvents(_ update: (inout [TimelineEvent]) -> Void) {
        if demoEnabled {
            guard var events = timelineState.data?.events else { return }
            update(&events)
            timelineState = .loaded(TimelinePayload(events: events))
        } else {
            updateUserDataIfNeeded { update(&$0.timelineEvents) }
        }
    }

    func addRacePeriod(_ period: RacePeriod) {
        updateUserDataIfNeeded { data in
            data.racePeriods.append(period)
        }
        if selectedPeriodID == "week" || selectedPeriodID.isEmpty {
            selectedPeriodID = period.id
        }
    }

    func updateRacePeriod(_ period: RacePeriod) {
        updateUserDataIfNeeded { data in
            guard let index = data.racePeriods.firstIndex(where: { $0.id == period.id }) else { return }
            data.racePeriods[index] = period
        }
    }

    func deleteRacePeriod(id: String) {
        updateUserDataIfNeeded { data in
            data.racePeriods.removeAll { $0.id == id }
        }
        if selectedPeriodID == id {
            selectedPeriodID = userData.racePeriods.first?.id ?? ""
        }
    }

    func addRaceDay(_ day: RaceDay, to periodID: String) {
        updateUserDataIfNeeded { data in
            guard let index = data.racePeriods.firstIndex(where: { $0.id == periodID }) else { return }
            data.racePeriods[index].days.append(day)
        }
    }

    func updateRaceDay(_ day: RaceDay, in periodID: String) {
        updateUserDataIfNeeded { data in
            guard let periodIndex = data.racePeriods.firstIndex(where: { $0.id == periodID }) else { return }
            guard let dayIndex = data.racePeriods[periodIndex].days.firstIndex(where: { $0.id == day.id }) else { return }
            data.racePeriods[periodIndex].days[dayIndex] = day
        }
    }

    func deleteRaceDay(id: String, from periodID: String) {
        updateUserDataIfNeeded { data in
            guard let periodIndex = data.racePeriods.firstIndex(where: { $0.id == periodID }) else { return }
            data.racePeriods[periodIndex].days.removeAll { $0.id == id }
        }
    }

    func setSelectedPeriod(_ id: String) {
        selectedPeriodID = id
        guard demoEnabled == false else { return }
        userData.selectedPeriodID = id
        userDataService.save(userData)
    }

    private func apply<T>(_ result: Result<T, Error>, to state: inout LoadState<T>) {
        switch result {
        case .success(let payload):
            state = .loaded(payload)
        case .failure(let error):
            state = .failed(error.localizedDescription)
        }
    }

    func setSummaryState(_ state: LoadState<SummaryPayload>) {
        summaryState = state
    }

    func setRaceState(_ state: LoadState<RacePayload>) {
        raceState = state
    }

    func setTimelineState(_ state: LoadState<TimelinePayload>) {
        timelineState = state
    }

    private func applyLocalData() {
        summaryState = .loaded(buildSummary(from: userData))
        raceState = .loaded(RacePayload(periods: userData.racePeriods))
        let sortedEvents = userData.timelineEvents.sorted(by: { $0.time > $1.time })
        timelineState = .loaded(TimelinePayload(events: sortedEvents))
        planLimits = userData.planLimits
        if let stored = userData.selectedPeriodID {
            selectedPeriodID = stored
        } else {
            selectedPeriodID = userData.racePeriods.first?.id ?? ""
        }
    }

    private func buildSummary(from data: UserData) -> SummaryPayload {
        let totalSpent = data.categories.reduce(0) { $0 + $1.spent }
        let ghostSpent = data.categories.reduce(0) { $0 + $1.ghost }
        let savings = ghostSpent - totalSpent
        return SummaryPayload(
            periodLabel: "Custom period",
            totalSpent: totalSpent,
            ghostSpent: ghostSpent,
            savings: savings,
            categories: data.categories,
            goals: data.goals,
            actions: data.actions
        )
    }

    private func updateUserDataIfNeeded(_ update: (inout UserData) -> Void) {
        if demoEnabled {
            userData = userDataService.load()
            demoEnabled = false
        }
        update(&userData)
        userDataService.save(userData)
        applyLocalData()
    }
}

enum LoadState<T> {
    case loading
    case loaded(T)
    case failed(String)

    var data: T? {
        if case let .loaded(value) = self { return value }
        return nil
    }
}
