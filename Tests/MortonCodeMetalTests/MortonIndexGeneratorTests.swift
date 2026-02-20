import XCTest
import Metal
import simd
@testable import MortonCodeMetal

final class MortonIndexGeneratorTests: XCTestCase {
    private var device: MTLDevice!
    private var queue: MTLCommandQueue!
    private var generator: MortonIndexGenerator!

    override func setUpWithError() throws {
        guard let createdDevice = MTLCreateSystemDefaultDevice() else {
            throw XCTSkip("Metal device is not available on this machine.")
        }

        self.device = createdDevice
        self.queue = try XCTUnwrap(createdDevice.makeCommandQueue())
        self.generator = try MortonIndexGenerator(device: createdDevice)
    }

    func testEncode2DUsingEncoderMatchesCPUReference() throws {
        struct PaddedPosition2D {
            var position: SIMD2<Float>
            var padding: SIMD2<Float>
        }

        let paddedPositions: [PaddedPosition2D] = [
            .init(position: SIMD2<Float>(0.0, 0.0), padding: .zero),
            .init(position: SIMD2<Float>(0.25, 0.5), padding: .zero),
            .init(position: SIMD2<Float>(1.0, 1.0), padding: .zero),
            .init(position: SIMD2<Float>(0.8, 0.1), padding: .zero),
            .init(position: SIMD2<Float>(0.33, 0.9), padding: .zero)
        ]

        let positionsOnly = paddedPositions.map(\.position)
        let bits: UInt32 = 10
        let options = Morton2DOptions(
            bitsPerAxis: bits,
            positionStride: MemoryLayout<PaddedPosition2D>.stride,
            positionOffset: 0,
            outputOffset: 0,
            bounds: .unit
        )

        let inputBuffer = try makeBuffer(from: paddedPositions)
        let outputBuffer = try makeEmptyOutputBuffer(count: paddedPositions.count)

        let commandBuffer = try XCTUnwrap(queue.makeCommandBuffer())
        let encoder = try XCTUnwrap(commandBuffer.makeComputeCommandEncoder())

        try generator.encode2D(
            positions: inputBuffer,
            count: paddedPositions.count,
            output: outputBuffer,
            options: options,
            using: encoder
        )

        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        XCTAssertEqual(commandBuffer.status, .completed)

        let result = readUInt32Values(from: outputBuffer, count: paddedPositions.count)
        let expected = positionsOnly.map {
            cpuMorton2D(
                position: $0,
                bitsPerAxis: bits,
                bounds: .unit
            )
        }

        XCTAssertEqual(result, expected)
    }

    func testEncode2DUsingCommandBufferMatchesCPUReference() throws {
        let positions: [SIMD2<Float>] = [
            SIMD2<Float>(0.1, 0.9),
            SIMD2<Float>(0.5, 0.5),
            SIMD2<Float>(0.8, 0.2),
            SIMD2<Float>(0.0, 1.0)
        ]

        let bits: UInt32 = 12
        let options = Morton2DOptions(bitsPerAxis: bits)

        let inputBuffer = try makeBuffer(from: positions)
        let outputBuffer = try makeEmptyOutputBuffer(count: positions.count)

        let commandBuffer = try XCTUnwrap(queue.makeCommandBuffer())
        try generator.encode2D(
            positions: inputBuffer,
            count: positions.count,
            output: outputBuffer,
            options: options,
            in: commandBuffer
        )

        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        XCTAssertEqual(commandBuffer.status, .completed)

        let result = readUInt32Values(from: outputBuffer, count: positions.count)
        let expected = positions.map {
            cpuMorton2D(position: $0, bitsPerAxis: bits, bounds: .unit)
        }

        XCTAssertEqual(result, expected)
    }

    func testEncode2DAutomaticCommandCreationMatchesCPUReference() throws {
        let positions: [SIMD2<Float>] = [
            SIMD2<Float>(0.15, 0.05),
            SIMD2<Float>(0.95, 0.25),
            SIMD2<Float>(0.25, 0.75),
            SIMD2<Float>(0.55, 0.45)
        ]

        let bits: UInt32 = 9
        let options = Morton2DOptions(bitsPerAxis: bits)

        let inputBuffer = try makeBuffer(from: positions)
        let outputBuffer = try makeEmptyOutputBuffer(count: positions.count)

        _ = try generator.encode2D(
            positions: inputBuffer,
            count: positions.count,
            output: outputBuffer,
            options: options
        )

        let result = readUInt32Values(from: outputBuffer, count: positions.count)
        let expected = positions.map {
            cpuMorton2D(position: $0, bitsPerAxis: bits, bounds: .unit)
        }

        XCTAssertEqual(result, expected)
    }

    func testEncode3DUsingEncoderMatchesCPUReference() throws {
        let positions: [SIMD3<Float>] = [
            SIMD3<Float>(0.1, 0.1, 0.1),
            SIMD3<Float>(0.9, 0.1, 0.3),
            SIMD3<Float>(0.2, 0.8, 0.4),
            SIMD3<Float>(1.0, 1.0, 1.0)
        ]

        let bits: UInt32 = 8
        let options = Morton3DOptions(bitsPerAxis: bits)

        let inputBuffer = try makeBuffer(from: positions)
        let outputBuffer = try makeEmptyOutputBuffer(count: positions.count)

        let commandBuffer = try XCTUnwrap(queue.makeCommandBuffer())
        let encoder = try XCTUnwrap(commandBuffer.makeComputeCommandEncoder())

        try generator.encode3D(
            positions: inputBuffer,
            count: positions.count,
            output: outputBuffer,
            options: options,
            using: encoder
        )

        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        XCTAssertEqual(commandBuffer.status, .completed)

        let result = readUInt32Values(from: outputBuffer, count: positions.count)
        let expected = positions.map {
            cpuMorton3D(position: $0, bitsPerAxis: bits, bounds: .unit)
        }

        XCTAssertEqual(result, expected)
    }

    func testEncode3DUsingCommandBufferMatchesCPUReference() throws {
        let positions: [SIMD3<Float>] = [
            SIMD3<Float>(0.0, 0.0, 0.0),
            SIMD3<Float>(0.5, 0.25, 0.75),
            SIMD3<Float>(0.3, 1.0, 0.1),
            SIMD3<Float>(0.99, 0.9, 0.4)
        ]

        let bits: UInt32 = 10
        let options = Morton3DOptions(bitsPerAxis: bits)

        let inputBuffer = try makeBuffer(from: positions)
        let outputBuffer = try makeEmptyOutputBuffer(count: positions.count)

        let commandBuffer = try XCTUnwrap(queue.makeCommandBuffer())
        try generator.encode3D(
            positions: inputBuffer,
            count: positions.count,
            output: outputBuffer,
            options: options,
            in: commandBuffer
        )

        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        XCTAssertEqual(commandBuffer.status, .completed)

        let result = readUInt32Values(from: outputBuffer, count: positions.count)
        let expected = positions.map {
            cpuMorton3D(position: $0, bitsPerAxis: bits, bounds: .unit)
        }

        XCTAssertEqual(result, expected)
    }

    func testEncode3DAutomaticCommandCreationWithOutputOffsetMatchesCPUReference() throws {
        let positions: [SIMD3<Float>] = [
            SIMD3<Float>(0.2, 0.3, 0.4),
            SIMD3<Float>(0.7, 0.8, 0.9),
            SIMD3<Float>(0.9, 0.2, 0.1)
        ]

        let bits: UInt32 = 7
        let outputOffset = MemoryLayout<UInt32>.stride
        let options = Morton3DOptions(bitsPerAxis: bits, outputOffset: outputOffset)

        let inputBuffer = try makeBuffer(from: positions)
        let outputLength = (positions.count + 1) * MemoryLayout<UInt32>.stride
        let outputBuffer = try XCTUnwrap(device.makeBuffer(length: outputLength, options: .storageModeShared))

        _ = try generator.encode3D(
            positions: inputBuffer,
            count: positions.count,
            output: outputBuffer,
            options: options
        )

        let result = readUInt32Values(
            from: outputBuffer,
            count: positions.count,
            offset: outputOffset
        )

        let expected = positions.map {
            cpuMorton3D(position: $0, bitsPerAxis: bits, bounds: .unit)
        }

        XCTAssertEqual(result, expected)
    }

    private func makeBuffer<T>(from values: [T]) throws -> MTLBuffer {
        let buffer = values.withUnsafeBytes { rawBytes in
            if rawBytes.count == 0 {
                return device.makeBuffer(length: 0, options: .storageModeShared)
            }

            guard let baseAddress = rawBytes.baseAddress else {
                return nil
            }

            return device.makeBuffer(
                bytes: baseAddress,
                length: rawBytes.count,
                options: .storageModeShared
            )
        }
        return try XCTUnwrap(buffer)
    }

    private func makeEmptyOutputBuffer(count: Int) throws -> MTLBuffer {
        let byteCount = count * MemoryLayout<UInt32>.stride
        return try XCTUnwrap(device.makeBuffer(length: byteCount, options: .storageModeShared))
    }

    private func readUInt32Values(from buffer: MTLBuffer, count: Int, offset: Int = 0) -> [UInt32] {
        let pointer = buffer.contents().advanced(by: offset).bindMemory(to: UInt32.self, capacity: count)
        return Array(UnsafeBufferPointer(start: pointer, count: count))
    }

    private func cpuMorton2D(
        position: SIMD2<Float>,
        bitsPerAxis: UInt32,
        bounds: MortonBounds2D
    ) -> UInt32 {
        let bits = min(bitsPerAxis, 16)
        let maxValue: UInt32 = (UInt32(1) << bits) - 1

        let qx = cpuQuantize(
            value: position.x,
            minValue: bounds.min.x,
            maxValue: bounds.max.x,
            maxQuantizedValue: maxValue
        )

        let qy = cpuQuantize(
            value: position.y,
            minValue: bounds.min.y,
            maxValue: bounds.max.y,
            maxQuantizedValue: maxValue
        )

        var code: UInt32 = 0
        for bit in 0..<bits {
            code |= UInt32((qx >> bit) & 1) << UInt32(bit * 2)
            code |= UInt32((qy >> bit) & 1) << UInt32(bit * 2 + 1)
        }

        return code
    }

    private func cpuMorton3D(
        position: SIMD3<Float>,
        bitsPerAxis: UInt32,
        bounds: MortonBounds3D
    ) -> UInt32 {
        let bits = min(bitsPerAxis, 10)
        let maxValue: UInt32 = (UInt32(1) << bits) - 1

        let qx = cpuQuantize(
            value: position.x,
            minValue: bounds.min.x,
            maxValue: bounds.max.x,
            maxQuantizedValue: maxValue
        )

        let qy = cpuQuantize(
            value: position.y,
            minValue: bounds.min.y,
            maxValue: bounds.max.y,
            maxQuantizedValue: maxValue
        )

        let qz = cpuQuantize(
            value: position.z,
            minValue: bounds.min.z,
            maxValue: bounds.max.z,
            maxQuantizedValue: maxValue
        )

        var code: UInt32 = 0
        for bit in 0..<bits {
            code |= UInt32((qx >> bit) & 1) << UInt32(bit * 3)
            code |= UInt32((qy >> bit) & 1) << UInt32(bit * 3 + 1)
            code |= UInt32((qz >> bit) & 1) << UInt32(bit * 3 + 2)
        }

        return code
    }

    private func cpuQuantize(
        value: Float,
        minValue: Float,
        maxValue: Float,
        maxQuantizedValue: UInt32
    ) -> UInt32 {
        let range = max(maxValue - minValue, 1e-20)
        let normalized = min(max((value - minValue) / range, 0), 1)
        let quantized = (normalized * Float(maxQuantizedValue)).rounded(.toNearestOrEven)
        return UInt32(quantized)
    }
}
