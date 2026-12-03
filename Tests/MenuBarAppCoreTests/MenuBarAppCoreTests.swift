import XCTest
@testable import MenuBarAppCore

final class SingleInstanceTests: XCTestCase {
    func testDetectsOtherInstanceButNotSelf() {
        let me = RunningProcess(pid: 10, executableName: "MenuBarApp")
        let other = RunningProcess(pid: 11, executableName: "MenuBarApp")
        let unrelated = RunningProcess(pid: 12, executableName: "Finder")

        XCTAssertFalse(SingleInstance.anotherInstanceRunning(
            selfPID: 10, executableName: "MenuBarApp", among: [me, unrelated]))
        XCTAssertTrue(SingleInstance.anotherInstanceRunning(
            selfPID: 10, executableName: "MenuBarApp", among: [me, other, unrelated]))
    }

    func testIgnoresProcessesWithoutExecutableName() {
        let nameless = RunningProcess(pid: 11, executableName: nil)
        XCTAssertFalse(SingleInstance.anotherInstanceRunning(
            selfPID: 10, executableName: "MenuBarApp", among: [nameless]))
    }
}

final class GreetingTests: XCTestCase {
    func testFirstAndLaterMessages() {
        XCTAssertEqual(Greeting.message(launchCount: 1), "This is the first time you've said hello.")
        XCTAssertEqual(Greeting.message(launchCount: 3), "You've said hello 3 times.")
    }
}
