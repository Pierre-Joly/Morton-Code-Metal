import simd

struct MortonKernelConfig {
    var count: UInt32
    var positionStride: UInt32
    var positionOffset: UInt32
    var outputOffset: UInt32
    var bitsPerAxis: UInt32
    var reserved0: UInt32
    var reserved1: UInt32
    var reserved2: UInt32
    var boundsMin: SIMD4<Float>
    var boundsMax: SIMD4<Float>

    init(
        count: UInt32,
        positionStride: UInt32,
        positionOffset: UInt32,
        outputOffset: UInt32,
        bitsPerAxis: UInt32,
        boundsMin: SIMD4<Float>,
        boundsMax: SIMD4<Float>
    ) {
        self.count = count
        self.positionStride = positionStride
        self.positionOffset = positionOffset
        self.outputOffset = outputOffset
        self.bitsPerAxis = bitsPerAxis
        self.reserved0 = 0
        self.reserved1 = 0
        self.reserved2 = 0
        self.boundsMin = boundsMin
        self.boundsMax = boundsMax
    }
}
