import XCTest
@testable import TaskrCore

final class HeatTierTests: XCTestCase {
    private let thresholds: [Double] = [0.5, 3, 8, 12]

    func testTiers() {
        XCTAssertEqual(HeatTier.tier(0, thresholds), 0)
        XCTAssertEqual(HeatTier.tier(0.49, thresholds), 0)
        XCTAssertEqual(HeatTier.tier(0.5, thresholds), 1)
        XCTAssertEqual(HeatTier.tier(3, thresholds), 2)
        XCTAssertEqual(HeatTier.tier(11.9, thresholds), 3)
        XCTAssertEqual(HeatTier.tier(12, thresholds), 4)
        XCTAssertEqual(HeatTier.tier(500, thresholds), 4)
    }

    func testNoThresholds() {
        XCTAssertEqual(HeatTier.tier(100, []), 0)
    }
}

final class BundlePathTests: XCTestCase {
    func testPlainApp() {
        XCTAssertEqual(BundlePath.outermostApp(of: "/Applications/Safari.app/Contents/MacOS/Safari"), "/Applications/Safari.app")
    }

    func testHelperInsideApp() {
        let helper = "/Applications/Claude.app/Contents/Frameworks/Claude Helper.app/Contents/MacOS/Claude Helper"
        XCTAssertEqual(BundlePath.outermostApp(of: helper), "/Applications/Claude.app")
    }

    func testNotInAnApp() {
        XCTAssertNil(BundlePath.outermostApp(of: "/usr/bin/nettop"))
        XCTAssertNil(BundlePath.outermostApp(of: ""))
    }
}

final class StartupImpactTests: XCTestCase {
    func testNotMeasuredUnderThirtySeconds() {
        XCTAssertEqual(StartupImpact.measure(cpuSeconds: 100, runningSeconds: 29), .notMeasured)
    }

    func testThresholds() {
        XCTAssertEqual(StartupImpact.measure(cpuSeconds: 0, runningSeconds: 100), .none)
        XCTAssertEqual(StartupImpact.measure(cpuSeconds: 0.5, runningSeconds: 100), .low)      // 0.005
        XCTAssertEqual(StartupImpact.measure(cpuSeconds: 5, runningSeconds: 100), .medium)     // 0.05
        XCTAssertEqual(StartupImpact.measure(cpuSeconds: 25, runningSeconds: 100), .high)      // 0.25
    }

    func testOrderingAndLabels() {
        XCTAssertLessThan(StartupImpact.none, .high)
        XCTAssertEqual(StartupImpact.notMeasured.label, "Not measured")
        XCTAssertEqual(StartupImpact.high.label, "High")
    }
}

final class ProcessFormatTests: XCTestCase {
    func testPercent() {
        XCTAssertEqual(ProcessFormat.percent(12.4), "12%")
        XCTAssertEqual(ProcessFormat.rowPercent(0.44), "0.4%")
    }

    func testDisk() {
        XCTAssertEqual(ProcessFormat.disk(0), "0 MB/s")
        XCTAssertEqual(ProcessFormat.disk(1_200_000), "1.2 MB/s")
    }

    func testNetwork() {
        XCTAssertEqual(ProcessFormat.network(0), "0 Mbps")
        XCTAssertEqual(ProcessFormat.network(425_000), "3.4 Mbps")        // 3.4 Mbps
        XCTAssertEqual(ProcessFormat.network(38_250_000), "306 Mbps")     // no decimal from 100 up
    }

    func testEnergyLevels() {
        XCTAssertEqual(ProcessFormat.energyLevel(watts: 0), 0)
        XCTAssertEqual(ProcessFormat.energyLevel(watts: 0.1), 1)
        XCTAssertEqual(ProcessFormat.energyLevel(watts: 0.5), 2)
        XCTAssertEqual(ProcessFormat.energyLevel(watts: 2), 3)
        XCTAssertEqual(ProcessFormat.energyLevel(watts: 10), 4)
        XCTAssertEqual(ProcessFormat.energyLabels.count, 5)
    }

    func testMemoryAsPercent() {
        XCTAssertEqual(ProcessFormat.memory(1_000, asPercent: true, installed: 10_000), "10.0%")
    }
}
