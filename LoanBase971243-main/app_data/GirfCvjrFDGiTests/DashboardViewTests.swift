import XCTest
import ViewInspector
import SwiftUI
@testable import GirfCvjrFDGi

@MainActor
final class DashboardViewTests: XCTestCase {
    func testGoalsButtonShowsSheet() throws {
        let store = GhostDataStore()
        store.setSummaryState(.loaded(TestDataFactory.summary()))
        let dashboard = DashboardView(store: store)
        let view = NavigationStack { dashboard }
        let tapExp = dashboard.inspection.inspect { view in
            let inspected = try view.inspect()
            let button = try inspected.find(ViewType.Button.self) { try $0.accessibilityIdentifier() == "section_header_action_Goals" }
            try button.tap()
            let dashboardView = try inspected.view(DashboardView.self)
            XCTAssertTrue(try dashboardView.actualView().showGoals)
        }
        ViewHosting.host(view: view)
        defer { ViewHosting.expel() }
        wait(for: [tapExp], timeout: 1)
    }
}
