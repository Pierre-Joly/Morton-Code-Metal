import Metal
import simd

public final class MortonIndexGenerator {
    public let device: MTLDevice

    private let pipelines: MortonPipelineStateStore
    private static let outputElementSize = MemoryLayout<UInt32>.stride
    private static let minPositionElement2D = MemoryLayout<Float>.stride * 2
    private static let minPositionElement3D = MemoryLayout<Float>.stride * 3

    public init(device: MTLDevice) throws {
        self.device = device
        self.pipelines = try MortonPipelineStateStore(device: device)
    }

    public func encode2D(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        options: Morton2DOptions = .init(),
        using encoder: MTLComputeCommandEncoder
    ) throws {
        try validateDeviceCompatibility(with: encoder.device)
        try validate2D(positions: positions, count: count, output: output, options: options)

        if count == 0 {
            return
        }

        var config = make2DConfig(count: count, options: options)
        encode(
            positions: positions,
            output: output,
            count: count,
            config: &config,
            pipeline: pipelines.encode2D,
            using: encoder
        )
    }

    public func encode2D(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        options: Morton2DOptions = .init(),
        in commandBuffer: MTLCommandBuffer
    ) throws {
        try validateDeviceCompatibility(with: commandBuffer.device)

        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw MortonCodeMetalError.unableToCreateCommandEncoder
        }

        defer { encoder.endEncoding() }

        try encode2D(
            positions: positions,
            count: count,
            output: output,
            options: options,
            using: encoder
        )
    }

    @discardableResult
    public func encode2D(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        options: Morton2DOptions = .init(),
        commandQueue: MTLCommandQueue? = nil,
        waitUntilCompleted: Bool = true
    ) throws -> MTLCommandBuffer {
        let queue: MTLCommandQueue

        if let commandQueue {
            queue = commandQueue
        } else {
            guard let createdQueue = device.makeCommandQueue() else {
                throw MortonCodeMetalError.unableToCreateCommandQueue
            }
            queue = createdQueue
        }

        try validateDeviceCompatibility(with: queue.device)

        guard let commandBuffer = queue.makeCommandBuffer() else {
            throw MortonCodeMetalError.unableToCreateCommandBuffer
        }

        try encode2D(
            positions: positions,
            count: count,
            output: output,
            options: options,
            in: commandBuffer
        )

        commandBuffer.commit()

        if waitUntilCompleted {
            try waitForCompletion(of: commandBuffer)
        }

        return commandBuffer
    }

    public func encode3D(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        options: Morton3DOptions = .init(),
        using encoder: MTLComputeCommandEncoder
    ) throws {
        try validateDeviceCompatibility(with: encoder.device)
        try validate3D(positions: positions, count: count, output: output, options: options)

        if count == 0 {
            return
        }

        var config = make3DConfig(count: count, options: options)
        encode(
            positions: positions,
            output: output,
            count: count,
            config: &config,
            pipeline: pipelines.encode3D,
            using: encoder
        )
    }

    public func encode3D(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        options: Morton3DOptions = .init(),
        in commandBuffer: MTLCommandBuffer
    ) throws {
        try validateDeviceCompatibility(with: commandBuffer.device)

        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw MortonCodeMetalError.unableToCreateCommandEncoder
        }

        defer { encoder.endEncoding() }

        try encode3D(
            positions: positions,
            count: count,
            output: output,
            options: options,
            using: encoder
        )
    }

    @discardableResult
    public func encode3D(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        options: Morton3DOptions = .init(),
        commandQueue: MTLCommandQueue? = nil,
        waitUntilCompleted: Bool = true
    ) throws -> MTLCommandBuffer {
        let queue: MTLCommandQueue

        if let commandQueue {
            queue = commandQueue
        } else {
            guard let createdQueue = device.makeCommandQueue() else {
                throw MortonCodeMetalError.unableToCreateCommandQueue
            }
            queue = createdQueue
        }

        try validateDeviceCompatibility(with: queue.device)

        guard let commandBuffer = queue.makeCommandBuffer() else {
            throw MortonCodeMetalError.unableToCreateCommandBuffer
        }

        try encode3D(
            positions: positions,
            count: count,
            output: output,
            options: options,
            in: commandBuffer
        )

        commandBuffer.commit()

        if waitUntilCompleted {
            try waitForCompletion(of: commandBuffer)
        }

        return commandBuffer
    }

    private func encode(
        positions: MTLBuffer,
        output: MTLBuffer,
        count: Int,
        config: inout MortonKernelConfig,
        pipeline: MTLComputePipelineState,
        using encoder: MTLComputeCommandEncoder
    ) {
        encoder.setComputePipelineState(pipeline)
        encoder.setBuffer(positions, offset: 0, index: 0)
        encoder.setBuffer(output, offset: 0, index: 1)
        encoder.setBytes(&config, length: MemoryLayout<MortonKernelConfig>.stride, index: 2)

        let threadsPerThreadgroupWidth = min(
            max(1, pipeline.threadExecutionWidth),
            max(1, pipeline.maxTotalThreadsPerThreadgroup)
        )

        let threadsPerThreadgroup = MTLSize(width: threadsPerThreadgroupWidth, height: 1, depth: 1)
        let threadCount = MTLSize(width: count, height: 1, depth: 1)

        encoder.dispatchThreads(threadCount, threadsPerThreadgroup: threadsPerThreadgroup)
    }

    private func validate2D(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        options: Morton2DOptions
    ) throws {
        guard Morton2DOptions.supportedBitsRange.contains(options.bitsPerAxis) else {
            throw MortonCodeMetalError.invalidBitsPerAxis(
                dimension: 2,
                value: options.bitsPerAxis,
                supported: Morton2DOptions.supportedBitsRange
            )
        }

        try validateCommon(
            positions: positions,
            count: count,
            output: output,
            positionStride: options.positionStride,
            positionOffset: options.positionOffset,
            outputOffset: options.outputOffset,
            minimumPositionSize: Self.minPositionElement2D
        )
    }

    private func validate3D(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        options: Morton3DOptions
    ) throws {
        guard Morton3DOptions.supportedBitsRange.contains(options.bitsPerAxis) else {
            throw MortonCodeMetalError.invalidBitsPerAxis(
                dimension: 3,
                value: options.bitsPerAxis,
                supported: Morton3DOptions.supportedBitsRange
            )
        }

        try validateCommon(
            positions: positions,
            count: count,
            output: output,
            positionStride: options.positionStride,
            positionOffset: options.positionOffset,
            outputOffset: options.outputOffset,
            minimumPositionSize: Self.minPositionElement3D
        )
    }

    private func validateCommon(
        positions: MTLBuffer,
        count: Int,
        output: MTLBuffer,
        positionStride: Int,
        positionOffset: Int,
        outputOffset: Int,
        minimumPositionSize: Int
    ) throws {
        guard count >= 0 else {
            throw MortonCodeMetalError.invalidCount(count)
        }

        guard count <= Int(UInt32.max) else {
            throw MortonCodeMetalError.invalidCount(count)
        }

        guard positionStride >= minimumPositionSize else {
            throw MortonCodeMetalError.invalidPositionStride(expectedAtLeast: minimumPositionSize, actual: positionStride)
        }

        guard positionStride <= Int(UInt32.max) else {
            throw MortonCodeMetalError.invalidOffset(name: "positionStride", value: positionStride)
        }

        guard positionOffset >= 0 else {
            throw MortonCodeMetalError.invalidOffset(name: "positionOffset", value: positionOffset)
        }

        guard positionOffset <= Int(UInt32.max) else {
            throw MortonCodeMetalError.invalidOffset(name: "positionOffset", value: positionOffset)
        }

        guard outputOffset >= 0 else {
            throw MortonCodeMetalError.invalidOffset(name: "outputOffset", value: outputOffset)
        }

        guard outputOffset <= Int(UInt32.max) else {
            throw MortonCodeMetalError.invalidOffset(name: "outputOffset", value: outputOffset)
        }

        guard outputOffset % Self.outputElementSize == 0 else {
            throw MortonCodeMetalError.outputOffsetNotAligned(
                value: outputOffset,
                requiredAlignment: Self.outputElementSize
            )
        }

        guard count > 0 else {
            return
        }

        let positionTailBytes = try checkedMultiply(count - 1, positionStride, context: "position tail byte count")
        let positionPrefix = try checkedAdd(positionOffset, positionTailBytes, context: "position byte count")
        let requiredPositionBytes = try checkedAdd(positionPrefix, minimumPositionSize, context: "position byte count")
        if positions.length < requiredPositionBytes {
            throw MortonCodeMetalError.bufferTooSmall(
                name: "positions",
                required: requiredPositionBytes,
                actual: positions.length
            )
        }

        let outputPayloadBytes = try checkedMultiply(count, Self.outputElementSize, context: "output byte count")
        let requiredOutputBytes = try checkedAdd(outputOffset, outputPayloadBytes, context: "output byte count")
        if output.length < requiredOutputBytes {
            throw MortonCodeMetalError.bufferTooSmall(
                name: "output",
                required: requiredOutputBytes,
                actual: output.length
            )
        }
    }

    private func waitForCompletion(of commandBuffer: MTLCommandBuffer) throws {
        commandBuffer.waitUntilCompleted()

        if commandBuffer.status != .completed {
            let message = commandBuffer.error?.localizedDescription
                ?? "Command buffer finished with status \(commandBuffer.status.rawValue)."
            throw MortonCodeMetalError.commandExecutionFailed(message)
        }
    }

    private func make2DConfig(count: Int, options: Morton2DOptions) -> MortonKernelConfig {
        MortonKernelConfig(
            count: UInt32(count),
            positionStride: UInt32(options.positionStride),
            positionOffset: UInt32(options.positionOffset),
            outputOffset: UInt32(options.outputOffset),
            bitsPerAxis: options.bitsPerAxis,
            boundsMin: SIMD4<Float>(options.bounds.min.x, options.bounds.min.y, 0, 0),
            boundsMax: SIMD4<Float>(options.bounds.max.x, options.bounds.max.y, 0, 0)
        )
    }

    private func make3DConfig(count: Int, options: Morton3DOptions) -> MortonKernelConfig {
        MortonKernelConfig(
            count: UInt32(count),
            positionStride: UInt32(options.positionStride),
            positionOffset: UInt32(options.positionOffset),
            outputOffset: UInt32(options.outputOffset),
            bitsPerAxis: options.bitsPerAxis,
            boundsMin: SIMD4<Float>(options.bounds.min.x, options.bounds.min.y, options.bounds.min.z, 0),
            boundsMax: SIMD4<Float>(options.bounds.max.x, options.bounds.max.y, options.bounds.max.z, 0)
        )
    }

    private func validateDeviceCompatibility(with otherDevice: MTLDevice) throws {
        if otherDevice.registryID != device.registryID {
            throw MortonCodeMetalError.incompatibleDevice(
                expected: device.name,
                actual: otherDevice.name
            )
        }
    }

    private func checkedAdd(_ lhs: Int, _ rhs: Int, context: String) throws -> Int {
        let (result, overflow) = lhs.addingReportingOverflow(rhs)
        if overflow {
            throw MortonCodeMetalError.numericOverflow(context: context)
        }
        return result
    }

    private func checkedMultiply(_ lhs: Int, _ rhs: Int, context: String) throws -> Int {
        let (result, overflow) = lhs.multipliedReportingOverflow(by: rhs)
        if overflow {
            throw MortonCodeMetalError.numericOverflow(context: context)
        }
        return result
    }
}
