import Foundation
import simd

public struct Morton2DOptions: Sendable {
    public static let supportedBitsRange: ClosedRange<UInt32> = 1...16

    public var bitsPerAxis: UInt32
    public var positionStride: Int
    public var positionOffset: Int
    public var outputOffset: Int
    public var bounds: MortonBounds2D

    public init(
        bitsPerAxis: UInt32 = 16,
        positionStride: Int = MemoryLayout<SIMD2<Float>>.stride,
        positionOffset: Int = 0,
        outputOffset: Int = 0,
        bounds: MortonBounds2D = .unit
    ) {
        self.bitsPerAxis = bitsPerAxis
        self.positionStride = positionStride
        self.positionOffset = positionOffset
        self.outputOffset = outputOffset
        self.bounds = bounds
    }
}

public struct Morton3DOptions: Sendable {
    public static let supportedBitsRange: ClosedRange<UInt32> = 1...10

    public var bitsPerAxis: UInt32
    public var positionStride: Int
    public var positionOffset: Int
    public var outputOffset: Int
    public var bounds: MortonBounds3D

    public init(
        bitsPerAxis: UInt32 = 10,
        positionStride: Int = MemoryLayout<SIMD3<Float>>.stride,
        positionOffset: Int = 0,
        outputOffset: Int = 0,
        bounds: MortonBounds3D = .unit
    ) {
        self.bitsPerAxis = bitsPerAxis
        self.positionStride = positionStride
        self.positionOffset = positionOffset
        self.outputOffset = outputOffset
        self.bounds = bounds
    }
}
