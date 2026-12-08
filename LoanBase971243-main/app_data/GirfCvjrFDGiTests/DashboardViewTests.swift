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
            let sections = try view.inspect().find(ViewType.VStack.self)
            let headers = sections.indices.compactMap { try? sections.view(SectionHeaderView.self, $0) }
            let goals = try XCTUnwrap(headers.first { try $0.actualView().title == "Goals" })
            XCTAssertFalse(view.showGoals)
            try goals.find(button: "View").tap()
            XCTAssertTrue(view.showGoals)
        }
        ViewHosting.host(view: view)
        defer { ViewHosting.expel() }
        wait(for: [tapExp], timeout: 1)
    }
}
