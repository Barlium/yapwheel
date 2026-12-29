import XCTest

class RunnerTests: XCTestCase {
  func testBundleIdentifierIsStable() {
    XCTAssertEqual(Bundle.main.bundleIdentifier, "app.yapwheel.controller")
  }
}
