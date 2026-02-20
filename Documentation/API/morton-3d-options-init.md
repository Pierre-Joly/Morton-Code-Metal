# `Morton3DOptions.init(bitsPerAxis:positionStride:positionOffset:outputOffset:bounds:)`

## Summary

Create options controlling 3D Morton encoding quantization and buffer layout.

## Call Forms

- `init(bitsPerAxis: UInt32 = 10, positionStride: Int = MemoryLayout<SIMD3<Float>>.stride, positionOffset: Int = 0, outputOffset: Int = 0, bounds: MortonBounds3D = .unit)`

## Arguments

| Name | Type | Default | Description |
|---|---|---|---|
| `bitsPerAxis` | `UInt32` | `10` | Quantization precision per axis (valid range `1...10`). |
| `positionStride` | `Int` | `MemoryLayout<SIMD3<Float>>.stride` | Byte stride between consecutive input positions. |
| `positionOffset` | `Int` | `0` | Byte offset where position data starts in `positions` buffer. |
| `outputOffset` | `Int` | `0` | Byte offset where Morton output starts in `output` buffer. |
| `bounds` | `MortonBounds3D` | `.unit` | Bounds used to normalize positions before quantization. |

## Returns

- Returns a `Morton3DOptions` value.

## Default Behavior

- Defaults assume tightly packed `SIMD3<Float>` positions in `[0, 1]` range.
- `bitsPerAxis` is validated by encode calls; invalid values throw.

## Examples

```swift
let options = Morton3DOptions(
    bitsPerAxis: 10,
    positionStride: MemoryLayout<SIMD3<Float>>.stride,
    positionOffset: 0,
    outputOffset: 0,
    bounds: MortonBounds3D(min: SIMD3<Float>(0, 0, 0), max: SIMD3<Float>(10, 10, 10))
)
```
