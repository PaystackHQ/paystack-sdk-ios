import XCTest

extension XCTestCase {

    func waitUntil(timeout: TimeInterval = 1.0,
                   file: StaticString = #filePath,
                   line: UInt = #line,
                   _ condition: @escaping () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                XCTFail("Timed out waiting for condition", file: file, line: line)
                return
            }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }
}
