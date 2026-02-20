kernel void morton_encode_2d(
    const device uchar* positions [[buffer(0)]],
    device uchar* output_bytes [[buffer(1)]],
    constant MortonKernelConfig& cfg [[buffer(2)]],
    uint gid [[thread_position_in_grid]]
) {
    if (gid >= cfg.count) {
        return;
    }

    uint bits = min(cfg.bitsPerAxis, 16u);
    uint max_q = max_quantized_value(bits);

    float2 position = load_position_2d(positions, gid, cfg);
    uint qx = quantize(position.x, cfg.boundsMin.x, cfg.boundsMax.x, max_q);
    uint qy = quantize(position.y, cfg.boundsMin.y, cfg.boundsMax.y, max_q);

    device uint* output = reinterpret_cast<device uint*>(output_bytes + cfg.outputOffset);
    output[gid] = morton_code_2d(qx, qy, bits);
}
