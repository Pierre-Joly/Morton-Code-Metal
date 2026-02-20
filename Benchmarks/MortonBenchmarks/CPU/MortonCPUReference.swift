import MortonCodeMetal
import simd

enum MortonCPUReference {
    static func encode2D(_ positions: [SIMD2<Float>], options: Morton2DOptions) -> [UInt32] {
        let bits = min(options.bitsPerAxis, 16)
        let maxQuantized: UInt32 = (UInt32(1) << bits) - 1

        return positions.map { position in
            let qx = quantize(
                value: position.x,
                minValue: options.bounds.min.x,
                maxValue: options.bounds.max.x,
                maxQuantized: maxQuantized
            )

            let qy = quantize(
                value: position.y,
                minValue: options.bounds.min.y,
                maxValue: options.bounds.max.y,
                maxQuantized: maxQuantized
            )

            var code: UInt32 = 0
            for bit in 0..<bits {
                code |= UInt32((qx >> bit) & 1) << UInt32(bit * 2)
                code |= UInt32((qy >> bit) & 1) << UInt32(bit * 2 + 1)
            }
            return code
        }
    }

    static func encode3D(_ positions: [SIMD3<Float>], options: Morton3DOptions) -> [UInt32] {
        let bits = min(options.bitsPerAxis, 10)
        let maxQuantized: UInt32 = (UInt32(1) << bits) - 1

        return positions.map { position in
            let qx = quantize(
                value: position.x,
                minValue: options.bounds.min.x,
                maxValue: options.bounds.max.x,
                maxQuantized: maxQuantized
            )

            let qy = quantize(
                value: position.y,
                minValue: options.bounds.min.y,
                maxValue: options.bounds.max.y,
                maxQuantized: maxQuantized
            )

            let qz = quantize(
                value: position.z,
                minValue: options.bounds.min.z,
                maxValue: options.bounds.max.z,
                maxQuantized: maxQuantized
            )

            var code: UInt32 = 0
            for bit in 0..<bits {
                code |= UInt32((qx >> bit) & 1) << UInt32(bit * 3)
                code |= UInt32((qy >> bit) & 1) << UInt32(bit * 3 + 1)
                code |= UInt32((qz >> bit) & 1) << UInt32(bit * 3 + 2)
            }
            return code
        }
    }

    private static func quantize(
        value: Float,
        minValue: Float,
        maxValue: Float,
        maxQuantized: UInt32
    ) -> UInt32 {
        let range = max(maxValue - minValue, 1e-20)
        let normalized = min(max((value - minValue) / range, 0), 1)
        return UInt32((normalized * Float(maxQuantized)).rounded(.toNearestOrEven))
    }
}
