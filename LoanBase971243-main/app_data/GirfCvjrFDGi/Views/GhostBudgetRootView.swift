import SwiftUI

struct GhostBudgetRootView: View {
    @StateObject private var store = GhostDataStore()

    var body: some View {
        TabView {
            NavigationStack {
                DashboardView(store: store)
            }
            .tabItem {
                Label("Dashboard", systemImage: "bolt.fill")
            }

            NavigationStack {
                RaceView(store: store)
            }
            .tabItem {
                Label("Race", systemImage: "flag.checkered")
            }

            NavigationStack {
                PlanView(store: store)
            }
            .tabItem {
                Label("Plan", systemImage: "slider.horizontal.3")
            }

            NavigationStack {
                TimelineView(store: store)
            }
            .tabItem {
                Label("Timeline", systemImage: "clock.arrow.circlepath")
            }

            NavigationStack {
                SettingsView(demoDataEnabled: $store.demoEnabled)
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .tint(.accentPrimary)
        .task {
            await store.loadAll(demoEnabled: store.demoEnabled)
        }
        .onChange(of: store.demoEnabled) { _, newValue in
            Task { await store.loadAll(demoEnabled: newValue) }
        }
    }
}

#Preview {
    PreviewDemoData.enable()
    return GhostBudgetRootView()
}
