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
            let goal = try view.inspect().find(ViewType.HStack.self, containing: "Weekend Free")
            try goal.find(button: "Pin goal").tap()
            let updatedGoal = try view.inspect().find(ViewType.HStack.self, containing: "Weekend Free")
            XCTAssertNoThrow(try updatedGoal.find(button: "Pinned"))
        }
        ViewHosting.host(view: view)
        defer { ViewHosting.expel() }
        wait(for: [exp], timeout: 1)
    }
}
