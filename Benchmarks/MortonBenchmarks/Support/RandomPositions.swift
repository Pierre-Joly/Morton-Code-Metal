import simd

enum RandomPositions {
    static func make2D(count: Int, seed: UInt64) -> [SIMD2<Float>] {
        var rng = SplitMix64(seed: seed)
        return (0..<count).map { _ in
            SIMD2<Float>(
                Float.random(in: 0...1, using: &rng),
                Float.random(in: 0...1, using: &rng)
            )
        }
    }

    static func make3D(count: Int, seed: UInt64) -> [SIMD3<Float>] {
        var rng = SplitMix64(seed: seed)
        return (0..<count).map { _ in
            SIMD3<Float>(
                Float.random(in: 0...1, using: &rng),
                Float.random(in: 0...1, using: &rng),
                Float.random(in: 0...1, using: &rng)
            )
        }
    }
}
