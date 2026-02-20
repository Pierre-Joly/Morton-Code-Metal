inline float2 load_position_2d(const device uchar* positions, uint index, constant MortonKernelConfig& cfg) {
    uint byte_offset = cfg.positionOffset + index * cfg.positionStride;
    const device packed_float2* ptr = reinterpret_cast<const device packed_float2*>(positions + byte_offset);
    packed_float2 packed_position = ptr[0];
    return float2(packed_position.x, packed_position.y);
}

inline float3 load_position_3d(const device uchar* positions, uint index, constant MortonKernelConfig& cfg) {
    uint byte_offset = cfg.positionOffset + index * cfg.positionStride;
    const device packed_float3* ptr = reinterpret_cast<const device packed_float3*>(positions + byte_offset);
    packed_float3 packed_position = ptr[0];
    return float3(packed_position.x, packed_position.y, packed_position.z);
}
