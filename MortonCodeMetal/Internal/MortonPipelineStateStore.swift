import Metal

final class MortonPipelineStateStore {
    let encode2D: MTLComputePipelineState
    let encode3D: MTLComputePipelineState

    init(device: MTLDevice) throws {
        let source = try MortonShaderSourceLoader.load()
        let library = try device.makeLibrary(source: source, options: nil)

        self.encode2D = try MortonPipelineStateStore.makePipeline(
            functionName: "morton_encode_2d",
            library: library,
            device: device
        )

        self.encode3D = try MortonPipelineStateStore.makePipeline(
            functionName: "morton_encode_3d",
            library: library,
            device: device
        )
    }

    private static func makePipeline(
        functionName: String,
        library: MTLLibrary,
        device: MTLDevice
    ) throws -> MTLComputePipelineState {
        guard let function = library.makeFunction(name: functionName) else {
            throw MortonCodeMetalError.functionNotFound(functionName)
        }

        do {
            return try device.makeComputePipelineState(function: function)
        } catch {
            throw MortonCodeMetalError.unableToCreatePipeline(functionName)
        }
    }
}
