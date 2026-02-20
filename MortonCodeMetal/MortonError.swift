import Foundation

public enum MortonCodeMetalError: Error, CustomStringConvertible {
    case invalidCount(Int)
    case invalidBitsPerAxis(dimension: Int, value: UInt32, supported: ClosedRange<UInt32>)
    case invalidPositionStride(expectedAtLeast: Int, actual: Int)
    case invalidOffset(name: String, value: Int)
    case outputOffsetNotAligned(value: Int, requiredAlignment: Int)
    case bufferTooSmall(name: String, required: Int, actual: Int)
    case numericOverflow(context: String)
    case missingShaderSource
    case functionNotFound(String)
    case unableToCreatePipeline(String)
    case unableToCreateCommandQueue
    case unableToCreateCommandBuffer
    case unableToCreateCommandEncoder
    case incompatibleDevice(expected: String, actual: String)
    case commandExecutionFailed(String)

    public var description: String {
        switch self {
        case let .invalidCount(value):
            return "Count must be in 0...\(UInt32.max), got \(value)."
        case let .invalidBitsPerAxis(dimension, value, supported):
            return "Bits per axis for \(dimension)D must be in \(supported), got \(value)."
        case let .invalidPositionStride(expectedAtLeast, actual):
            return "Position stride must be >= \(expectedAtLeast), got \(actual)."
        case let .invalidOffset(name, value):
            return "\(name) must be >= 0, got \(value)."
        case let .outputOffsetNotAligned(value, requiredAlignment):
            return "Output offset \(value) must be aligned to \(requiredAlignment) bytes."
        case let .bufferTooSmall(name, required, actual):
            return "\(name) is too small. Required at least \(required) bytes, got \(actual)."
        case let .numericOverflow(context):
            return "Numeric overflow while computing \(context)."
        case .missingShaderSource:
            return "Failed to load Morton metal shader source from package resources."
        case let .functionNotFound(name):
            return "Metal function not found: \(name)."
        case let .unableToCreatePipeline(name):
            return "Unable to create pipeline state for function: \(name)."
        case .unableToCreateCommandQueue:
            return "Unable to create Metal command queue."
        case .unableToCreateCommandBuffer:
            return "Unable to create Metal command buffer."
        case .unableToCreateCommandEncoder:
            return "Unable to create Metal compute encoder."
        case let .incompatibleDevice(expected, actual):
            return "The provided command object was created on device '\(actual)' but this generator uses '\(expected)'."
        case let .commandExecutionFailed(message):
            return "GPU command execution failed: \(message)"
        }
    }
}
