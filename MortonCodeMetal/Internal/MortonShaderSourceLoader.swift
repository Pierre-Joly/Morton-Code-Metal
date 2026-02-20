import Foundation

enum MortonShaderSourceLoader {
    private static let shaderModuleNames: [String] = [
        "MortonTypes",
        "MortonMath",
        "MortonEncoding",
        "MortonPositionIO",
        "Morton2DKernel",
        "Morton3DKernel"
    ]

    static func load() throws -> String {
        let parts = try shaderModuleNames.map { moduleName in
            try loadSource(moduleName: moduleName)
        }

        return parts.joined(separator: "\n\n")
    }

    private static func loadSource(moduleName: String) throws -> String {
        let candidates: [URL?] = [
            Bundle.module.url(forResource: moduleName, withExtension: "metal", subdirectory: "Shaders"),
            Bundle.module.url(forResource: moduleName, withExtension: "metal")
        ]

        for candidate in candidates {
            if let url = candidate {
                return try String(contentsOf: url)
            }
        }

        throw MortonCodeMetalError.missingShaderSource
    }
}
