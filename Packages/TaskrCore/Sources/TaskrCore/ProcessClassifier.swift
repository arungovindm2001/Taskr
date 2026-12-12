//
//  ProcessClassifier.swift
//  TaskrCore
//
//  Decides which row a process belongs to and which section of the list that row sits in.
//

import Foundation

/// The three top-level sections of the Processes list.
public enum ProcessKind: String, CaseIterable, Sendable {
    /// Regular Dock apps.
    case apps
    /// Helpers, daemons and agents that don't belong to the operating system.
    case background
    /// Processes that ship with macOS.
    case macOS
}

/// Where one process goes: the group it joins and how that group is shown.
public struct ProcessClassification: Equatable, Sendable {
    /// Bundle path, executable path, or `name:<name>` when the path can't be read.
    public let id: String
    public let name: String
    public let kind: ProcessKind
    /// Path used to look up the row icon, or `nil` for the generic icon.
    public let iconPath: String?
}

public enum ProcessClassifier {
    /// Path prefixes that identify operating-system executables.
    public static let systemPrefixes = ["/System/", "/usr/", "/sbin/", "/bin/", "/Library/Apple/", "/private/var/"]

    public static func isSystem(_ executable: String) -> Bool {
        systemPrefixes.contains { executable.hasPrefix($0) }
    }

    /// Classifies a process.
    ///
    /// - Parameters:
    ///   - processName: The short kernel name, used when the executable path can't be read.
    ///   - executable: Full executable path, or empty for protected processes.
    ///   - regularApps: Bundle path → display name for running Dock apps.
    public static func classify(processName: String, executable: String,
                                regularApps: [String: String]) -> ProcessClassification {
        let bundle = BundlePath.outermostApp(of: executable)
        if let bundle, let appName = regularApps[bundle] {
            return ProcessClassification(id: bundle, name: appName, kind: .apps, iconPath: bundle)
        }
        if let bundle {
            let name = URL(fileURLWithPath: bundle).deletingPathExtension().lastPathComponent
            return ProcessClassification(id: bundle, name: name,
                                         kind: isSystem(executable) ? .macOS : .background, iconPath: bundle)
        }
        if executable.isEmpty {
            // Protected processes (kernel_task, launchd children, …) are macOS, grouped by name.
            return ProcessClassification(id: "name:\(processName)", name: processName, kind: .macOS, iconPath: nil)
        }
        return ProcessClassification(id: executable, name: processName,
                                     kind: isSystem(executable) ? .macOS : .background, iconPath: executable)
    }
}
