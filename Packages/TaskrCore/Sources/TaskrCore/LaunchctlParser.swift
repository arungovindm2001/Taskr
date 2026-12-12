//
//  LaunchctlParser.swift
//  TaskrCore
//
//  Reads the job list printed by `launchctl print <domain>`.
//

import Foundation

/// One job from a launchd domain.
public struct LaunchctlJob: Equatable, Sendable {
    public let label: String
    /// The process id while the job is running, `nil` when it isn't.
    public let pid: Int32?
}

/// Parses `launchctl print` output.
public enum LaunchctlParser {
    /// Reads the `services = { … }` block: one `PID  status  label` line per job.
    ///
    /// launchd prints `-` or `0` as the PID of a job that isn't running. Per-launch `application.*` jobs
    /// (one for every open app) are skipped.
    public static func jobs(from output: String) -> [LaunchctlJob] {
        var jobs: [LaunchctlJob] = []
        var inBlock = false
        for raw in output.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if !inBlock { inBlock = line == "services = {"; continue }
            if line == "}" { break }
            let parts = line.split(whereSeparator: { $0 == " " || $0 == "\t" })
            guard parts.count >= 3 else { continue }
            let label = String(parts[2])
            if label.hasPrefix("application.") { continue }
            jobs.append(LaunchctlJob(label: label, pid: Int32(parts[0]).flatMap { $0 > 0 ? $0 : nil }))
        }
        return jobs
    }
}
