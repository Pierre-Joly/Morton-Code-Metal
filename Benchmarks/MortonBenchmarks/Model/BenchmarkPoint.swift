import Foundation

struct BenchmarkPoint {
    let count: Int
    let cpuMedianMs: Double
    let gpuMedianMs: Double

    var speedup: Double {
        cpuMedianMs / max(gpuMedianMs, 0.000_001)
    }
}
