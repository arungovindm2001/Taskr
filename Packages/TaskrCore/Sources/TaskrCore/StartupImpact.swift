//
//  StartupImpact.swift
//  TaskrCore
//
//  How heavily a startup item has weighed on the machine.
//

/// Startup impact, as Windows words it.
public enum StartupImpact: Int, Comparable, Sendable {
    case notMeasured, none, low, medium, high

    public var label: String {
        switch self {
        case .notMeasured: "Not measured"
        case .none: "None"
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        }
    }

    public static func < (a: StartupImpact, b: StartupImpact) -> Bool { a.rawValue < b.rawValue }

    /// Seconds an item must have been running before its impact is judged.
    public static let minimumRunningSeconds = 30.0

    /// Impact from an item's recorded CPU time: the average number of cores it kept busy while running.
    public static func measure(cpuSeconds: Double, runningSeconds: Double) -> StartupImpact {
        guard runningSeconds >= minimumRunningSeconds else { return .notMeasured }
        switch cpuSeconds / runningSeconds {
        case ..<0.005: return .none
        case ..<0.05: return .low
        case ..<0.25: return .medium
        default: return .high
        }
    }
}
