import SwiftUI

struct DashboardView: View {
    @ObservedObject var store: GhostDataStore
    @State var showGoals = false
    internal let inspection = Inspection<Self>()
    @State private var showAddCategory = false
    @State private var showAddGoal = false
    @State private var showAddAction = false

    var body: some View {
        ZStack {
            Color.surfacePrimary
                .ignoresSafeArea()

            switch store.summaryState {
            case .loading:
                LoadingStateView(message: "Loading your ghost sprint")
            case .failed(let message):
                ErrorStateView(message: message) {
                    Task { await store.loadAll(demoEnabled: UserDefaults.standard.bool(forKey: "demoDataEnabled")) }
                }
            case .loaded(let summary):
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.xl) {
                        summaryHeader(summary)
                        ghostReferenceCard()
                        SectionHeaderView(title: "Category split", subtitle: "Equal cards stay balanced", actionTitle: "Add") {
                            showAddCategory = true
                        }
                        if summary.categories.isEmpty {
                            emptyCard(message: "No categories yet. Create data or enable demo in Settings.", actionTitle: "Create category") {
                                showAddCategory = true
                            }
                        } else {
                            LazyVGrid(columns: LayoutConstants.gridColumns, spacing: Spacing.l) {
                                ForEach(summary.categories) { category in
                                    NavigationLink(value: category) {
                                        CategoryCardView(category: category)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityIdentifier("category_\(category.id)")
                                }
                            }
                            .padding(.horizontal, Spacing.l)
                        }

                        SectionHeaderView(title: "Goals", subtitle: "Progress rings", actionTitle: "View") {
                            showGoals = true
                        }
                        if summary.goals.isEmpty {
                            emptyCard(message: "No goals yet. Create data or enable demo in Settings.", actionTitle: "Create goal") {
                                showAddGoal = true
                            }
                        } else {
                            goalsPreview(summary.goals)
                                .padding(.horizontal, Spacing.l)
                        }

                        SectionHeaderView(title: "Quick actions", subtitle: "Small wins", actionTitle: nil, action: nil)
                        quickActions(summary.actions)
                            .padding(.horizontal, Spacing.l)
                    }
                    .padding(.vertical, Spacing.l)
                }
                .sheet(isPresented: $showGoals) {
                    GoalsView(store: store)
                }
                .sheet(isPresented: $showAddCategory) {
                    NavigationStack {
                        CategoryEditorView { category in
                            store.addCategory(category)
                        }
                    }
                }
                .sheet(isPresented: $showAddGoal) {
                    NavigationStack {
                        GoalEditorView { goal in
                            store.addGoal(goal)
                        }
                    }
                }
                .sheet(isPresented: $showAddAction) {
                    NavigationStack {
                        ActionStepEditorView { action in
                            store.addAction(action)
                        }
                    }
                }
                .navigationDestination(for: Category.self) { category in
                    CategoryDetailView(
                        category: category,
                        actions: summary.actions,
                        onUpdate: { updated in store.updateCategory(updated) },
                        onDelete: { store.deleteCategory(id: category.id) },
                        store: store
                    )
                }
                .navigationTitle("Dashboard")
            }
        }
        .onReceive(inspection.notice) { inspection.visit(self, $0) }
    }

    private func summaryHeader(_ summary: SummaryPayload) -> some View {
        GhostCard {
            VStack(alignment: .leading, spacing: Spacing.m) {
                HStack {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(summary.periodLabel)
                            .textStyle(.caption)
                            .foregroundStyle(Color.textOnSecondary)
                        Text("Ghost Sprint")
                            .textStyle(.titleLarge)
                            .foregroundStyle(Color.textOnSecondary)
                    }
                    Spacer(minLength: Spacing.s)
                    Gauge(value: summary.totalSpent, in: 0...max(summary.ghostSpent, 1)) {
                        Text("Spend")
                            .textStyle(.caption)
                            .foregroundStyle(Color.textOnSecondary)
                    } currentValueLabel: {
                        Text("$\(summary.totalSpent, specifier: "%.0f")")
                            .textStyle(.caption)
                            .foregroundStyle(Color.textOnSecondary)
                    }
                    .tint(Color.accentPrimary)
                }
                SplitBarView(spent: summary.totalSpent, ghost: summary.ghostSpent)
                HStack {
                    MetricRow(title: "Ghost", value: String(format: "$%.0f", summary.ghostSpent))
                    MetricRow(title: "Saved", value: String(format: "$%.0f", summary.savings))
                }
            }
        }
        .padding(.horizontal, Spacing.l)
    }

    private func ghostReferenceCard() -> some View {
        GhostCard {
            VStack(alignment: .leading, spacing: Spacing.m) {
                Text("Ghost reference")
                    .textStyle(.titleMedium)
                    .foregroundStyle(Color.textOnSecondary)
                switch store.ghostReferenceState {
                case .loading:
                    HStack(spacing: Spacing.s) {
                        ProgressView()
                            .tint(.accentPrimary)
                        Text("Fetching ghost snapshot")
                            .textStyle(.caption)
                            .foregroundStyle(Color.textOnSecondary)
                    }
                case .failed:
                    Text("Ghost snapshot unavailable")
                        .textStyle(.caption)
                        .foregroundStyle(Color.textOnSecondary)
                case .loaded(let ghost):
                    Text(ghost.periodLabel)
                        .textStyle(.caption)
                        .foregroundStyle(Color.textOnSecondary)
                    SplitBarView(spent: ghost.totalSpent, ghost: ghost.ghostSpent)
                    HStack {
                        MetricRow(title: "Ghost spent", value: String(format: "$%.0f", ghost.totalSpent))
                        MetricRow(title: "Ghost target", value: String(format: "$%.0f", ghost.ghostSpent))
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.l)
    }

    private func goalsPreview(_ goals: [Goal]) -> some View {
        GhostCard {
            HStack(alignment: .top, spacing: Spacing.l) {
                ForEach(goals.prefix(3)) { goal in
                    RingProgressView(progress: goal.progress, label: goal.title)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func quickActions(_ actions: [ActionStep]) -> some View {
        GhostCard {
            VStack(alignment: .leading, spacing: Spacing.m) {
                Button(action: { showAddCategory = true }) {
                    actionRow(title: "Add category", subtitle: "Build your split")
                }
                Button(action: { showAddGoal = true }) {
                    actionRow(title: "Add goal", subtitle: "Set a target")
                }
                Button(action: { showAddAction = true }) {
                    actionRow(title: "Add action", subtitle: "Create a step")
                }

                if actions.isEmpty {
                    Text("No actions yet. Create data or enable demo in Settings.")
                        .textStyle(.caption)
                        .foregroundStyle(Color.textOnSecondary)
                }
            }
        }
    }

    private func actionRow(title: String, subtitle: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .textStyle(.body)
                    .foregroundStyle(Color.textOnSecondary)
                Text(subtitle)
                    .textStyle(.caption)
                    .foregroundStyle(Color.textOnSecondary)
            }
            Spacer(minLength: Spacing.s)
            Image(systemName: "plus.circle.fill")
                .foregroundStyle(Color.accentPrimary)
        }
        .padding(Spacing.m)
        .background(Color.surfaceTertiary)
        .cornerRadius(LayoutConstants.cardCornerRadius)
    }

    private func emptyCard(message: String, actionTitle: String, action: @escaping () -> Void) -> some View {
        GhostCard {
            VStack(alignment: .leading, spacing: Spacing.m) {
                Text(message)
                    .textStyle(.body)
                    .foregroundStyle(Color.textOnSecondary)
                PrimaryButton(title: actionTitle, action: action)
            }
        }
        .padding(.horizontal, Spacing.l)
    }
}

#Preview {
    PreviewDemoData.enable()
    return DashboardView(store: GhostDataStore())
}
