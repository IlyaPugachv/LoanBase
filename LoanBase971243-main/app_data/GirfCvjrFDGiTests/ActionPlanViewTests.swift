import XCTest
import ViewInspector
@testable import GirfCvjrFDGi

@MainActor
final class ActionPlanViewTests: XCTestCase {
    func testTogglingStepUpdatesProgress() throws {
        let store = GhostDataStore()
        store.setSummaryState(.loaded(TestDataFactory.summary()))
        let view = ActionPlanView(store: store)
        let exp = view.inspection.inspect { view in
            XCTAssertNoThrow(try view.inspect().find(text: "33% done"))
            let toggle = try view.inspect().find(ViewType.Toggle.self, containing: "Cook at home 2x")
            XCTAssertFalse(try toggle.isOn())
            try toggle.tap()
            XCTAssertNoThrow(try view.inspect().find(text: "66% done"))
        }
        ViewHosting.host(view: view)
        defer { ViewHosting.expel() }
        wait(for: [exp], timeout: 1)
    }
}
