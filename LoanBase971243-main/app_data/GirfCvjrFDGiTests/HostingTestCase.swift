import XCTest
import ViewInspector

@MainActor
class HostingTestCase: XCTestCase {
    override func tearDown() {
        ViewHosting.expel()
        super.tearDown()
    }
}
