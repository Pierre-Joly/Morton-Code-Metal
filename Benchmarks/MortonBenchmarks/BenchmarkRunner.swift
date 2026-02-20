import Foundation
import Metal
import MortonCodeMetal
import simd

enum BenchmarkError: Error, CustomStringConvertible {
    case noMetalDevice
    case noCommandQueue
    case bufferAllocationFailed(name: String, length: Int)
    case outputMismatch(dimension: String, count: Int)
    case commandBufferFailed(String)

    var description: String {
        switch self {
        case .noMetalDevice:
            return "No Metal device is available."
        case .noCommandQueue:
            return "Unable to create command queue."
        case let .bufferAllocationFailed(name, length):
            return "Unable to allocate \(name) buffer of \(length) bytes."
        case let .outputMismatch(dimension, count):
            return "GPU output mismatch for \(dimension) benchmark with \(count) points."
        case let .commandBufferFailed(message):
            return "Command buffer failed: \(message)"
        }
    }
}

enum BenchmarkRunner {
    static func run(configuration: BenchmarkConfiguration) throws {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw BenchmarkError.noMetalDevice
        }

        guard let queue = device.makeCommandQueue() else {
            throw BenchmarkError.noCommandQueue
        }

        let generator = try MortonIndexGenerator(device: device)

        print("Morton benchmark")
        print("Device: \(device.name)")
        print("Warmup: \(configuration.warmupIterations), iterations: \(configuration.measurementIterations)")
        print("Sizes: \(configuration.sizes.map(String.init).joined(separator: ", "))")
        print("CPU baseline: pure Swift reference (Swift standard library has no built-in Morton encoder).")
        print("")

        var twoDPoints = [BenchmarkPoint]()
        var threeDPoints = [BenchmarkPoint]()

        for count in configuration.sizes {
            let twoDPoint = try run2D(
                count: count,
                device: device,
                queue: queue,
                generator: generator,
                configuration: configuration
            )
            let threeDPoint = try run3D(
                count: count,
                device: device,
                queue: queue,
                generator: generator,
                configuration: configuration
            )

            twoDPoints.append(twoDPoint)
            threeDPoints.append(threeDPoint)
            print("")
        }

        let resultsDirectory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appending(path: "Benchmarks")
            .appending(path: "results", directoryHint: .isDirectory)

        try BenchmarkPlotWriter.writeLogLogPlots(
            directory: resultsDirectory,
            deviceName: device.name,
            twoD: twoDPoints,
            threeD: threeDPoints
        )

        print("Generated plots:")
        print("- \(resultsDirectory.appending(path: "benchmark_plot_2d.svg").path)")
        print("- \(resultsDirectory.appending(path: "benchmark_plot_3d.svg").path)")
    }

    private static func run2D(
        count: Int,
        device: MTLDevice,
        queue: MTLCommandQueue,
        generator: MortonIndexGenerator,
        configuration: BenchmarkConfiguration
    ) throws -> BenchmarkPoint {
        let options = Morton2DOptions(bitsPerAxis: 16)
        let positions = RandomPositions.make2D(count: count, seed: 0xCAFE_BABE ^ UInt64(count))
        let expected = MortonCPUReference.encode2D(positions, options: options)

        let inputBuffer = try makeBuffer(device: device, values: positions, name: "2D input")
        let outputBuffer = try makeOutputBuffer(device: device, count: count, name: "2D output")

        try runGPU2D(generator: generator, queue: queue, input: inputBuffer, output: outputBuffer, count: count, options: options)

        let actual = readUInt32Values(from: outputBuffer, count: count)
        guard actual == expected else {
            throw BenchmarkError.outputMismatch(dimension: "2D", count: count)
        }

        let cpuStats = BenchmarkTimer.measure(
            warmupIterations: configuration.warmupIterations,
            measurementIterations: configuration.measurementIterations
        ) {
            _ = MortonCPUReference.encode2D(positions, options: options)
        }

        let gpuStats = try BenchmarkTimer.measure(
            warmupIterations: configuration.warmupIterations,
            measurementIterations: configuration.measurementIterations
        ) {
            try runGPU2D(
                generator: generator,
                queue: queue,
                input: inputBuffer,
                output: outputBuffer,
                count: count,
                options: options
            )
        }

        let point = BenchmarkPoint(count: count, cpuMedianMs: cpuStats.medianMs, gpuMedianMs: gpuStats.medianMs)
        printLine(label: "2D", point: point)
        return point
    }

    private static func run3D(
        count: Int,
        device: MTLDevice,
        queue: MTLCommandQueue,
        generator: MortonIndexGenerator,
        configuration: BenchmarkConfiguration
    ) throws -> BenchmarkPoint {
        let options = Morton3DOptions(bitsPerAxis: 10)
        let positions = RandomPositions.make3D(count: count, seed: 0xABCD_EF12 ^ UInt64(count))
        let expected = MortonCPUReference.encode3D(positions, options: options)

        let inputBuffer = try makeBuffer(device: device, values: positions, name: "3D input")
        let outputBuffer = try makeOutputBuffer(device: device, count: count, name: "3D output")

        try runGPU3D(generator: generator, queue: queue, input: inputBuffer, output: outputBuffer, count: count, options: options)

        let actual = readUInt32Values(from: outputBuffer, count: count)
        guard actual == expected else {
            throw BenchmarkError.outputMismatch(dimension: "3D", count: count)
        }

        let cpuStats = BenchmarkTimer.measure(
            warmupIterations: configuration.warmupIterations,
            measurementIterations: configuration.measurementIterations
        ) {
            _ = MortonCPUReference.encode3D(positions, options: options)
        }

        let gpuStats = try BenchmarkTimer.measure(
            warmupIterations: configuration.warmupIterations,
            measurementIterations: configuration.measurementIterations
        ) {
            try runGPU3D(
                generator: generator,
                queue: queue,
                input: inputBuffer,
                output: outputBuffer,
                count: count,
                options: options
            )
        }

        let point = BenchmarkPoint(count: count, cpuMedianMs: cpuStats.medianMs, gpuMedianMs: gpuStats.medianMs)
        printLine(label: "3D", point: point)
        return point
    }

    private static func runGPU2D(
        generator: MortonIndexGenerator,
        queue: MTLCommandQueue,
        input: MTLBuffer,
        output: MTLBuffer,
        count: Int,
        options: Morton2DOptions
    ) throws {
        guard let commandBuffer = queue.makeCommandBuffer() else {
            throw BenchmarkError.noCommandQueue
        }

        try generator.encode2D(
            positions: input,
            count: count,
            output: output,
            options: options,
            in: commandBuffer
        )

        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        guard commandBuffer.status == .completed else {
            throw BenchmarkError.commandBufferFailed(commandBuffer.error?.localizedDescription ?? "unknown failure")
        }
    }

    private static func runGPU3D(
        generator: MortonIndexGenerator,
        queue: MTLCommandQueue,
        input: MTLBuffer,
        output: MTLBuffer,
        count: Int,
        options: Morton3DOptions
    ) throws {
        guard let commandBuffer = queue.makeCommandBuffer() else {
            throw BenchmarkError.noCommandQueue
        }

        try generator.encode3D(
            positions: input,
            count: count,
            output: output,
            options: options,
            in: commandBuffer
        )

        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        guard commandBuffer.status == .completed else {
            throw BenchmarkError.commandBufferFailed(commandBuffer.error?.localizedDescription ?? "unknown failure")
        }
    }

    private static func makeOutputBuffer(
        device: MTLDevice,
        count: Int,
        name: String
    ) throws -> MTLBuffer {
        let length = count * MemoryLayout<UInt32>.stride
        guard let buffer = device.makeBuffer(length: length, options: .storageModeShared) else {
            throw BenchmarkError.bufferAllocationFailed(name: name, length: length)
        }

        return buffer
    }

    private static func makeBuffer<T>(
        device: MTLDevice,
        values: [T],
        name: String
    ) throws -> MTLBuffer {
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

        guard let buffer else {
            throw BenchmarkError.bufferAllocationFailed(name: name, length: values.count * MemoryLayout<T>.stride)
        }

        return buffer
    }

    private static func readUInt32Values(from buffer: MTLBuffer, count: Int) -> [UInt32] {
        let pointer = buffer.contents().bindMemory(to: UInt32.self, capacity: count)
        return Array(UnsafeBufferPointer(start: pointer, count: count))
    }

    private static func printLine(
        label: String,
        point: BenchmarkPoint
    ) {
        let cpuMpts = throughputMpts(count: point.count, medianMs: point.cpuMedianMs)
        let gpuMpts = throughputMpts(count: point.count, medianMs: point.gpuMedianMs)

        print(
            "\(label) N=\(point.count) | " +
            "CPU median=\(format(point.cpuMedianMs)) ms (\(format(cpuMpts)) Mpts/s) | " +
            "GPU median=\(format(point.gpuMedianMs)) ms (\(format(gpuMpts)) Mpts/s) | " +
            "speedup x\(format(point.speedup))"
        )
    }

    private static func throughputMpts(count: Int, medianMs: Double) -> Double {
        let seconds = medianMs / 1_000
        guard seconds > 0 else {
            return .infinity
        }

        return (Double(count) / seconds) / 1_000_000
    }

    private static func format(_ value: Double) -> String {
        if value.isInfinite {
            return "inf"
        }

        return String(format: "%.3f", value)
    }
}
