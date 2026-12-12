//
//  HeatTier.swift
//  TaskrCore
//
//  Which of the four heat steps a value falls into.
//

/// Maps a value onto the heat tints used for table cells.
public enum HeatTier {
    /// Tier for `value`: 0 below the first threshold, up to `thresholds.count` at or above the last.
    public static func tier(_ value: Double, _ thresholds: [Double]) -> Int {
        var tier = 0
        for (index, threshold) in thresholds.enumerated() where value >= threshold { tier = index + 1 }
        return tier
    }
}
