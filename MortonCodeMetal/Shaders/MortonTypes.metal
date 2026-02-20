#include <metal_stdlib>
using namespace metal;

struct MortonKernelConfig {
    uint count;
    uint positionStride;
    uint positionOffset;
    uint outputOffset;
    uint bitsPerAxis;
    uint reserved0;
    uint reserved1;
    uint reserved2;
    float4 boundsMin;
    float4 boundsMax;
};
