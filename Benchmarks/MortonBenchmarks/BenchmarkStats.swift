import Foundation

struct BenchmarkStats {
    let durationsNs: [UInt64]

    var minNs: UInt64 { durationsNs.min() ?? 0 }
    var maxNs: UInt64 { durationsNs.max() ?? 0 }

    var medianNs: UInt64 {
        guard !durationsNs.isEmpty else {
            return 0
        }

        let sorted = durationsNs.sorted()
        return sorted[sorted.count / 2]
    }

    var averageNs: UInt64 {
        guard !durationsNs.isEmpty else {
            return 0
        }

        let total = durationsNs.reduce(0, +)
        return total / UInt64(durationsNs.count)
    }

    func milliseconds(from value: UInt64) -> Double {
        Double(value) / 1_000_000.0
    }

    var medianMs: Double { milliseconds(from: medianNs) }
    var minMs: Double { milliseconds(from: minNs) }
    var maxMs: Double { milliseconds(from: maxNs) }
    var averageMs: Double { milliseconds(from: averageNs) }
}

enum BenchmarkTimer {
    static func measure(
        warmupIterations: Int,
        measurementIterations: Int,
        task: () throws -> Void
    ) rethrows -> BenchmarkStats {
        if warmupIterations > 0 {
            for _ in 0..<warmupIterations {
                try task()
            }
        }

        var durations = [UInt64]()
        durations.reserveCapacity(measurementIterations)

        for _ in 0..<measurementIterations {
            let start = DispatchTime.now().uptimeNanoseconds
            try task()
            let end = DispatchTime.now().uptimeNanoseconds
            durations.append(end - start)
        }

        return BenchmarkStats(durationsNs: durations)
    }
}
