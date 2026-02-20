# `MortonBounds3D.init(min:max:)`

## Summary

Create explicit 3D normalization bounds for Morton encoding.

## Call Forms

- `init(min: SIMD3<Float>, max: SIMD3<Float>)`

## Arguments

| Name | Type | Default | Description |
|---|---|---|---|
| `min` | `SIMD3<Float>` | - | Minimum corner of the normalization range. |
| `max` | `SIMD3<Float>` | - | Maximum corner of the normalization range. |

## Returns

- Returns a `MortonBounds3D` value.

## Default Behavior

- Use `.unit` (`[0, 1]` per axis) when no custom bounds are needed.
- Encoding clamps normalized coordinates to `[0, 1]`.

## Examples

```swift
let bounds = MortonBounds3D(
    min: SIMD3<Float>(-1, -1, -1),
    max: SIMD3<Float>(1, 1, 1)
)
```
