# `encode2D`

## Summary

Encode 2D positions into `UInt32` Morton indices on GPU.

## Call Forms

- `encode2D(positions: MTLBuffer, count: Int, output: MTLBuffer, options: Morton2DOptions = .init(), using encoder: MTLComputeCommandEncoder) throws`
- `encode2D(positions: MTLBuffer, count: Int, output: MTLBuffer, options: Morton2DOptions = .init(), in commandBuffer: MTLCommandBuffer) throws`
- `encode2D(positions: MTLBuffer, count: Int, output: MTLBuffer, options: Morton2DOptions = .init(), commandQueue: MTLCommandQueue? = nil, waitUntilCompleted: Bool = true) throws -> MTLCommandBuffer`

## Arguments

| Name | Type | Default | Description |
|---|---|---|---|
| `positions` | `MTLBuffer` | - | Input GPU buffer containing 2D positions. |
| `count` | `Int` | - | Number of positions to encode. |
| `output` | `MTLBuffer` | - | Output GPU buffer for `UInt32` Morton codes. |
| `options` | `Morton2DOptions` | `.init()` | 2D quantization/bounds/stride/offset configuration. |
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
try generator.encode2D(
    positions: positionsBuffer,
    count: particleCount,
    output: mortonBuffer,
    options: Morton2DOptions(bitsPerAxis: 16),
    in: commandBuffer
)
```

```swift
_ = try generator.encode2D(
    positions: positionsBuffer,
    count: particleCount,
    output: mortonBuffer,
    options: Morton2DOptions(),
    commandQueue: queue,
    waitUntilCompleted: true
)
```
