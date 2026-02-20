# `MortonIndexGenerator.init(device:)`

## Summary

Create a Morton encoder bound to a specific Metal device.

## Call Forms

- `init(device: MTLDevice) throws`

## Arguments

| Name | Type | Default | Description |
|---|---|---|---|
| `device` | `MTLDevice` | - | Metal device used to build compute pipelines and issue work. |

## Returns

- Returns a configured `MortonIndexGenerator`.

## Default Behavior

- Loads bundled Metal shader source.
- Builds pipeline states for 2D and 3D kernels.
- Throws if shaders are missing or pipeline creation fails.

## Examples

```swift
import Metal
import MortonCodeMetal

let device = MTLCreateSystemDefaultDevice()!
let generator = try MortonIndexGenerator(device: device)
```
