//
//  NetworkSampler.swift
//  Taskr
//
//  Per-process network throughput from a long-lived `nettop` child process.
//

import Foundation
import TaskrCore

/// Per-process network throughput, read from one long-lived `nettop` process.
///
/// `nettop -P -d -L 0 -s 1` prints one CSV block per second with the bytes each process moved
/// during that second. We parse the stream on a background thread and keep the latest block.
nonisolated final class NetworkSampler: @unchecked Sendable {
    private let lock = NSLock()
    private var process: Process?
    private var pending = ""
    private var parser = NettopParser()

    func start() {
        lock.lock(); defer { lock.unlock() }
        guard process == nil else { return }

        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/nettop")
        p.arguments = ["-P", "-d", "-L", "0", "-s", "1", "-n", "-x", "-J", "bytes_in,bytes_out"]
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = FileHandle.nullDevice
        pipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if data.isEmpty { handle.readabilityHandler = nil; return }
            self?.consume(String(decoding: data, as: UTF8.self))
        }
        do {
            try p.run()
            process = p
        } catch {
            pipe.fileHandleForReading.readabilityHandler = nil
        }
    }

    func stop() {
        lock.lock(); defer { lock.unlock() }
        process?.terminate()
        process = nil
        pending = ""; parser.reset()
    }

    /// True once at least one complete, non-baseline sample has arrived.
    var hasData: Bool {
        lock.lock(); defer { lock.unlock() }
        return parser.hasData
    }

    /// Bytes per second by pid, from the most recent sample.
    func rates() -> [Int32: Double] {
        lock.lock(); defer { lock.unlock() }
        return parser.latest
    }

    // MARK: Parsing

    private func consume(_ chunk: String) {
        lock.lock(); defer { lock.unlock() }
        pending += chunk
        while let nl = pending.firstIndex(of: "\n") {
            let line = String(pending[..<nl]).trimmingCharacters(in: .whitespaces)
            pending.removeSubrange(...nl)
            parser.handle(line)
        }
    }
}
