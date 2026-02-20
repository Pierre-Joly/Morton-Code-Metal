# MortonCodeMetal Documentation

This is the global documentation entry point for `MortonCodeMetal`.

## What This Library Provides

- GPU Morton (Z-order) index generation for `SIMD2<Float>` and `SIMD3<Float>` position buffers.
- `UInt32` Morton output buffer generation.
- Three integration modes:
  - Direct call (library creates/commits command buffer)
  - Append to existing `MTLCommandBuffer`
  - Append to existing `MTLComputeCommandEncoder`

## Encoding Model

- Input positions are normalized to `[0, 1]` from the configured bounds.
- Values are quantized to integer bins (`bitsPerAxis`).
- Quantized bits are interleaved into `UInt32` Morton codes.
- One output code is produced per input position.

## API Reference

### Constructors

- [`MortonIndexGenerator.init(device:)`](Documentation/API/morton-index-generator-init.md)
- [`MortonBounds2D.init(min:max:)`](Documentation/API/morton-bounds-2d-init.md)
- [`MortonBounds3D.init(min:max:)`](Documentation/API/morton-bounds-3d-init.md)
- [`Morton2DOptions.init(bitsPerAxis:positionStride:positionOffset:outputOffset:bounds:)`](Documentation/API/morton-2d-options-init.md)
- [`Morton3DOptions.init(bitsPerAxis:positionStride:positionOffset:outputOffset:bounds:)`](Documentation/API/morton-3d-options-init.md)

### Encoding Functions

- [`encode2D`](Documentation/API/encode-2d.md)
- [`encode3D`](Documentation/API/encode-3d.md)
