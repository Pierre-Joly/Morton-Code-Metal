# `encode3D`

## Summary

Encode 3D positions into `UInt32` Morton indices on GPU.

## Call Forms

- `encode3D(positions: MTLBuffer, count: Int, output: MTLBuffer, options: Morton3DOptions = .init(), using encoder: MTLComputeCommandEncoder) throws`
- `encode3D(positions: MTLBuffer, count: Int, output: MTLBuffer, options: Morton3DOptions = .init(), in commandBuffer: MTLCommandBuffer) throws`
- `encode3D(positions: MTLBuffer, count: Int, output: MTLBuffer, options: Morton3DOptions = .init(), commandQueue: MTLCommandQueue? = nil, waitUntilCompleted: Bool = true) throws -> MTLCommandBuffer`

## Arguments

| Name | Type | Default | Description |
|---|---|---|---|
| `positions` | `MTLBuffer` | - | Input GPU buffer containing 3D positions. |
| `count` | `Int` | - | Number of positions to encode. |
| `output` | `MTLBuffer` | - | Output GPU buffer for `UInt32` Morton codes. |
| `options` | `Morton3DOptions` | `.init()` | 3D quantization/bounds/stride/offset configuration. |
| `encoder` | `MTLComputeCommandEncoder` | - | Existing compute encoder to append work into. |
| `commandBuffer` | `MTLCommandBuffer` | - | Existing command buffer to append a compute pass into. |
| `commandQueue` | `MTLCommandQueue?` | `nil` | Queue used to create a command buffer in direct-call mode. |
| `waitUntilCompleted` | `Bool` | `true` | Wait for GPU completion before returning in direct-call mode. |

## Returns

- Encoder and command-buffer forms return `Void`.
- Direct-call form returns the committed `MTLCommandBuffer`.

## Default Behavior

- Validates `count`, stride, offsets, alignment, and buffer sizes.
- Validates the command object device matches the generator device.
- If `count == 0`, no dispatch is encoded.
- If `commandQueue == nil`, a queue is created from the generator device.
- With `waitUntilCompleted == true`, the call waits and throws on GPU failure.

## Examples

```swift
try generator.encode3D(
    positions: positionsBuffer,
    count: particleCount,
    output: mortonBuffer,
    options: Morton3DOptions(bitsPerAxis: 10),
    using: encoder
)
```

```swift
_ = try generator.encode3D(
    positions: positionsBuffer,
    count: particleCount,
    output: mortonBuffer,
    options: Morton3DOptions(),
    commandQueue: nil,
    waitUntilCompleted: true
)
```
