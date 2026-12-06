import XCTest
@testable import GirfCvjrFDGi

extension Inspection {
    func inspect(after delay: TimeInterval = 0, file: StaticString = #file, line: UInt = #line, _ callback: @escaping (V) throws -> Void) -> XCTestExpectation {
        let expectation = XCTestExpectation(description: "View inspection")
        register(line: line) { view in
            do {
                try callback(view)
            } catch {
                XCTFail("Inspection failed: \(error)", file: file, line: line)
            }
            expectation.fulfill()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            self.notice.send(line)
        }
        return expectation
    }
}
