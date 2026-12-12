//
//  NettopParser.swift
//  TaskrCore
//
//  Reads the CSV stream printed by `nettop -P -d -L 0 -s 1 -J bytes_in,bytes_out`.
//

import Foundation

/// Turns `nettop` output into bytes moved per process, one line at a time.
///
/// `nettop` prints one block per sample. Each block starts with a header such as `time,,bytes_in,bytes_out,`
/// and is followed by rows like `12:00:01.123,Safari.4321,1024,512,`. The first block is empty and the second
/// is a cumulative baseline, so the first real rates are in the third block.
public struct NettopParser: Sendable {
    /// Bytes (in + out) per pid in the most recent complete, non-baseline block.
    public private(set) var latest: [Int32: Double] = [:]
    /// Number of header lines seen so far.
    public private(set) var blocksSeen = 0
    /// `true` once a complete, non-baseline block has arrived.
    public var hasData: Bool { blocksSeen >= 3 }

    private var building: [Int32: Double] = [:]
    private var processColumn = 0
    private var inColumn = 1
    private var outColumn = 2

    public init() {}

    /// Forgets everything, as if no output had been read.
    public mutating func reset() { self = NettopParser() }

    /// Feeds one line of output (without its newline).
    public mutating func handle(_ line: String) {
        let fields = line.split(separator: ",", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }

        // Column positions come from the header, so a leading "time" column (or its absence) doesn't matter.
        if let bytesIn = fields.firstIndex(of: "bytes_in"), let bytesOut = fields.firstIndex(of: "bytes_out") {
            commit()
            inColumn = bytesIn
            outColumn = bytesOut
            processColumn = fields.firstIndex(of: "") ?? 0
            return
        }

        // Data row: "<time>,<name>.<pid>,<bytes_in>,<bytes_out>,"
        guard fields.count > max(processColumn, inColumn, outColumn),
              let dot = fields[processColumn].lastIndex(of: "."),
              let pid = Int32(fields[processColumn][fields[processColumn].index(after: dot)...]),
              let bytesIn = Double(fields[inColumn]),
              let bytesOut = Double(fields[outColumn]) else { return }
        building[pid, default: 0] += bytesIn + bytesOut
    }

    private mutating func commit() {
        blocksSeen += 1
        if blocksSeen >= 3 { latest = building }
        building = [:]
    }
}
