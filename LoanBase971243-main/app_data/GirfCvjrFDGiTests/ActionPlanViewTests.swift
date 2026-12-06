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
            let inspected = try view.inspect()
            let initialText = try inspected.find(ViewType.Text.self) { try $0.string() == "33% done" }
            XCTAssertNotNil(initialText)

            let toggle = try inspected.find(ViewType.Toggle.self) { try $0.accessibilityIdentifier() == "action_step_a1" }
            try toggle.tap()

            let updatedText = try inspected.find(ViewType.Text.self) { try $0.string() == "66% done" }
            XCTAssertNotNil(updatedText)
        }
        ViewHosting.host(view: view)
        defer { ViewHosting.expel() }
        wait(for: [exp], timeout: 1)
    }
}
