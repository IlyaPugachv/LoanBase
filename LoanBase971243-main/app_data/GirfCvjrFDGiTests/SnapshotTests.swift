import XCTest
import SnapshotTesting
import SwiftUI
@testable import GirfCvjrFDGi

@MainActor
final class SnapshotTests: XCTestCase {
    private let record = false

    func testDashboardSnapshot() {
        let store = GhostDataStore()
        store.setSummaryState(.loaded(TestDataFactory.summary()))
        let view = NavigationStack { DashboardView(store: store) }
        assertSnapshot(matching: view, as: .image(layout: .fixed(width: 320, height: 640)), record: record)
    }

    func testRaceSnapshot() {
        let store = GhostDataStore()
        store.setRaceState(.loaded(TestDataFactory.race()))
        let view = NavigationStack { RaceView(store: store) }
        assertSnapshot(matching: view, as: .image(layout: .fixed(width: 320, height: 640)), record: record)
    }

    func testPlanSnapshot() {
        let store = GhostDataStore()
        let summary = TestDataFactory.summary()
        store.setSummaryState(.loaded(summary))
        store.planLimits = summary.categories.map { PlanLimit(id: $0.id, name: $0.name, icon: $0.icon, limit: $0.ghost, risk: $0.risk) }
        let view = NavigationStack { PlanView(store: store) }
        assertSnapshot(matching: view, as: .image(layout: .fixed(width: 320, height: 640)), record: record)
    }
}
