//
//  BundlePath.swift
//  TaskrCore
//
//  Finding the app a helper process belongs to.
//

/// Helpers for paths inside app bundles.
public enum BundlePath {
    /// The outermost `.app` bundle containing an executable, e.g. `/Applications/Claude.app` for
    /// `/Applications/Claude.app/Contents/Frameworks/Claude Helper.app/Contents/MacOS/Claude Helper`,
    /// or `nil` if the executable isn't inside an app.
    public static func outermostApp(of executable: String) -> String? {
        guard let range = executable.range(of: ".app/") else { return nil }
        return String(executable[..<range.lowerBound]) + ".app"
    }
}
