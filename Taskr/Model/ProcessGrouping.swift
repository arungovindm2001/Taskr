//
//  ProcessGrouping.swift
//  Taskr
//
//  Turns a flat list of process snapshots into the grouped, categorized structure the list displays.
//

import Foundation
import TaskrCore

/// Builds `ProcessGroup`s from raw samples.
enum ProcessGrouping {
    /// The outermost `.app` bundle containing an executable, e.g. `/Applications/Claude.app`, or `nil`.
    nonisolated static func bundlePath(_ executable: String) -> String? {
        BundlePath.outermostApp(of: executable)
    }

    /// Groups `snapshots` by app bundle (or executable) and assigns each group a category.
    ///
    /// - Parameter regularApps: Bundle path → display name for running Dock apps. A group whose bundle
    ///   is in this map is an app; otherwise it is classified by where its executable lives.
    static func build(_ snapshots: [ProcessSnapshot], regularApps: [String: String]) -> [ProcessGroup] {
        let alive = Set(snapshots.map(\.pid))
        ProcessPaths.prune(alive: alive)
        ProcessOwners.prune(alive: alive)
        ProcessArchitecture.prune(alive: alive)
        var groups: [String: ProcessGroup] = [:]

        for snapshot in snapshots {
            let executable = ProcessPaths.path(for: snapshot.pid)
            let key = ProcessClassifier.classify(processName: snapshot.name, executable: executable,
                                                 regularApps: regularApps)

            if groups[key.id] == nil {
                groups[key.id] = ProcessGroup(id: key.id, name: key.name,
                                              category: ProcessCategory(rawValue: key.kind.rawValue) ?? .background,
                                              iconPath: key.iconPath, processes: [])
            }
            groups[key.id]?.processes.append(snapshot)
        }
        return Array(groups.values)
    }
}
