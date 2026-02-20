# `Morton2DOptions.init(bitsPerAxis:positionStride:positionOffset:outputOffset:bounds:)`

## Summary

Create options controlling 2D Morton encoding quantization and buffer layout.

## Call Forms

- `init(bitsPerAxis: UInt32 = 16, positionStride: Int = MemoryLayout<SIMD2<Float>>.stride, positionOffset: Int = 0, outputOffset: Int = 0, bounds: MortonBounds2D = .unit)`

## Arguments

| Name | Type | Default | Description |
|---|---|---|---|
| `bitsPerAxis` | `UInt32` | `16` | Quantization precision per axis (valid range `1...16`). |
| `positionStride` | `Int` | `MemoryLayout<SIMD2<Float>>.stride` | Byte stride between consecutive input positions. |
| `positionOffset` | `Int` | `0` | Byte offset where position data starts in `positions` buffer. |
| `outputOffset` | `Int` | `0` | Byte offset where Morton output starts in `output` buffer. |
| `bounds` | `MortonBounds2D` | `.unit` | Bounds used to normalize positions before quantization. |

## Returns

- Returns a `Morton2DOptions` value.

## Default Behavior

- Defaults assume tightly packed `SIMD2<Float>` positions in `[0, 1]` range.
- `bitsPerAxis` is validated by encode calls; invalid values throw.

## Examples

```swift
let options = Morton2DOptions(
    bitsPerAxis: 12,
    positionStride: MemoryLayout<SIMD2<Float>>.stride,
    positionOffset: 0,
    outputOffset: 0,
    bounds: MortonBounds2D(min: SIMD2<Float>(-1, -1), max: SIMD2<Float>(1, 1))
)
```
