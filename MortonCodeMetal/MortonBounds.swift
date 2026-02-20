import simd

public struct MortonBounds2D: Sendable {
    public var min: SIMD2<Float>
    public var max: SIMD2<Float>

    public init(min: SIMD2<Float>, max: SIMD2<Float>) {
        self.min = min
        self.max = max
    }

    public static let unit = MortonBounds2D(
        min: SIMD2<Float>(repeating: 0),
        max: SIMD2<Float>(repeating: 1)
    )
}

public struct MortonBounds3D: Sendable {
    public var min: SIMD3<Float>
    public var max: SIMD3<Float>

    public init(min: SIMD3<Float>, max: SIMD3<Float>) {
        self.min = min
        self.max = max
    }

    public static let unit = MortonBounds3D(
        min: SIMD3<Float>(repeating: 0),
        max: SIMD3<Float>(repeating: 1)
    )
}
