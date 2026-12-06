import XCTest
import ViewInspector
@testable import GirfCvjrFDGi

@MainActor
final class GoalsViewTests: XCTestCase {
    func testPinGoalUpdatesButton() throws {
        let store = GhostDataStore()
        store.setSummaryState(.loaded(TestDataFactory.summary()))
        let view = GoalsView(store: store)
        let exp = view.inspection.inspect { view in
            let inspected = try view.inspect()
            let button = try inspected.find(ViewType.Button.self) { try $0.accessibilityIdentifier() == "pin_goal_goal1" }
            try button.tap()
            let pinnedText = try inspected.find(ViewType.Text.self) { try $0.string() == "Pinned" }
            XCTAssertNotNil(pinnedText)
        }
        ViewHosting.host(view: view)
        defer { ViewHosting.expel() }
        wait(for: [exp], timeout: 1)
    }
}
