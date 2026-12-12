import XCTest
@testable import TaskrCore

final class LaunchctlParserTests: XCTestCase {
    private let sample = """
    system = {
        type = system
        services = {
          1234      -       com.apple.running
             -      0       com.apple.stopped
             0      0       com.apple.zero
          77        0       application.com.example.App.123.456
          88        0       com.example.helper
        }
        endpoints = {
          99 foo bar
        }
    }
    """

    func testReadsRunningAndStoppedJobs() {
        let jobs = LaunchctlParser.jobs(from: sample)
        XCTAssertEqual(jobs.map(\.label), ["com.apple.running", "com.apple.stopped", "com.apple.zero", "com.example.helper"])
        XCTAssertEqual(jobs[0].pid, 1234)
        XCTAssertNil(jobs[1].pid)   // "-"
        XCTAssertNil(jobs[2].pid)   // "0"
        XCTAssertEqual(jobs[3].pid, 88)
    }

    func testSkipsPerLaunchApplicationJobs() {
        XCTAssertFalse(LaunchctlParser.jobs(from: sample).contains { $0.label.hasPrefix("application.") })
    }

    func testStopsAtEndOfServicesBlock() {
        XCTAssertFalse(LaunchctlParser.jobs(from: sample).contains { $0.label == "bar" })
    }

    func testEmptyOrUnrelatedOutput() {
        XCTAssertTrue(LaunchctlParser.jobs(from: "").isEmpty)
        XCTAssertTrue(LaunchctlParser.jobs(from: "no services here").isEmpty)
    }
}
