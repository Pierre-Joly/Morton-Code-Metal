# `MortonBounds2D.init(min:max:)`

## Summary

Create explicit 2D normalization bounds for Morton encoding.

## Call Forms

- `init(min: SIMD2<Float>, max: SIMD2<Float>)`

## Arguments

| Name | Type | Default | Description |
|---|---|---|---|
| `min` | `SIMD2<Float>` | - | Minimum corner of the normalization range. |
| `max` | `SIMD2<Float>` | - | Maximum corner of the normalization range. |

## Returns

- Returns a `MortonBounds2D` value.

## Default Behavior

- Use `.unit` (`[0, 1]` per axis) when no custom bounds are needed.
- Encoding clamps normalized coordinates to `[0, 1]`.

## Examples

```swift
let bounds = MortonBounds2D(
    min: SIMD2<Float>(-100, -100),
    max: SIMD2<Float>(100, 100)
)
```
