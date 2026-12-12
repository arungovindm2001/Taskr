import XCTest
@testable import TaskrCore

final class ProcessClassifierTests: XCTestCase {
    private let dockApps = ["/Applications/Claude.app": "Claude"]

    func testDockAppAndItsHelpersShareOneGroup() {
        let main = ProcessClassifier.classify(processName: "Claude",
            executable: "/Applications/Claude.app/Contents/MacOS/Claude", regularApps: dockApps)
        let helper = ProcessClassifier.classify(processName: "Claude Helper",
            executable: "/Applications/Claude.app/Contents/Frameworks/Claude Helper.app/Contents/MacOS/Claude Helper",
            regularApps: dockApps)
        XCTAssertEqual(main, helper)
        XCTAssertEqual(main.id, "/Applications/Claude.app")
        XCTAssertEqual(main.name, "Claude")
        XCTAssertEqual(main.kind, .apps)
        XCTAssertEqual(main.iconPath, "/Applications/Claude.app")
    }

    func testBundleNotInDockIsBackgroundNamedAfterBundle() {
        let c = ProcessClassifier.classify(processName: "Shottr",
            executable: "/Applications/Shottr.app/Contents/MacOS/Shottr", regularApps: dockApps)
        XCTAssertEqual(c.kind, .background)
        XCTAssertEqual(c.name, "Shottr")
        XCTAssertEqual(c.id, "/Applications/Shottr.app")
    }

    func testSystemBundleIsMacOS() {
        let c = ProcessClassifier.classify(processName: "Finder",
            executable: "/System/Library/CoreServices/Finder.app/Contents/MacOS/Finder", regularApps: [:])
        XCTAssertEqual(c.kind, .macOS)
        XCTAssertEqual(c.name, "Finder")
    }

    func testBareSystemExecutable() {
        let c = ProcessClassifier.classify(processName: "launchd", executable: "/sbin/launchd", regularApps: [:])
        XCTAssertEqual(c, ProcessClassification(id: "/sbin/launchd", name: "launchd", kind: .macOS, iconPath: "/sbin/launchd"))
    }

    func testBareUserExecutableIsBackground() {
        let c = ProcessClassifier.classify(processName: "node", executable: "/opt/homebrew/bin/node", regularApps: [:])
        XCTAssertEqual(c.kind, .background)
        XCTAssertEqual(c.id, "/opt/homebrew/bin/node")
    }

    func testUnreadablePathGroupsByNameAsMacOS() {
        let c = ProcessClassifier.classify(processName: "kernel_task", executable: "", regularApps: [:])
        XCTAssertEqual(c.id, "name:kernel_task")
        XCTAssertEqual(c.kind, .macOS)
        XCTAssertNil(c.iconPath)
    }

    func testIsSystemPrefixes() {
        XCTAssertTrue(ProcessClassifier.isSystem("/usr/libexec/trustd"))
        XCTAssertTrue(ProcessClassifier.isSystem("/private/var/db/foo"))
        XCTAssertFalse(ProcessClassifier.isSystem("/usr2/bin/x"))
        XCTAssertFalse(ProcessClassifier.isSystem("/Applications/X.app/Contents/MacOS/X"))
    }
}
