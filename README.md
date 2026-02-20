# MortonCodeMetal

High-performance GPU Morton (Z-order) index generation for 2D/3D position buffers on Apple GPUs (Metal), packaged as a Swift library.

`MortonCodeMetal` is designed for pipelines where you need to:
- encode spatial positions into Morton keys on GPU,
- control command encoding integration (direct call, command buffer, or compute encoder),
- configure quantization precision and normalization bounds explicitly.

## Why Use This Library

- GPU Morton encoding for both 2D and 3D.
- `UInt32` Morton output buffer.
- Three integration modes:
  - direct call,
  - append to existing `MTLCommandBuffer`,
  - append to existing `MTLComputeCommandEncoder`.
- Explicit control over bounds, stride, and buffer offsets.
- Built-in validation for counts, offsets, stride, and buffer capacity.
- Tested against a CPU reference implementation.

## Requirements

- macOS 13+
- Metal-capable Apple device
- Swift tools 5.10 (`Package.swift`)

## Installation (Swift Package Manager)

Add dependency:

```swift
.package(url: "https://github.com/<your-org>/MortonCodeMetal.git", branch: "main")
```

Then add product dependency:

```swift
.product(name: "MortonCodeMetal", package: "MortonCodeMetal")
```

## Quick Start (Buffer API)

```swift
import Metal
import MortonCodeMetal
import simd

let device = MTLCreateSystemDefaultDevice()!
let queue = device.makeCommandQueue()!

let generator = try MortonIndexGenerator(device: device)

let positions: [SIMD3<Float>] = [
    SIMD3<Float>(0.1, 0.2, 0.3),
    SIMD3<Float>(0.8, 0.4, 0.9)
]

let positionsBuffer = device.makeBuffer(
    bytes: positions,
    length: positions.count * MemoryLayout<SIMD3<Float>>.stride,
    options: .storageModeShared
)!

let mortonBuffer = device.makeBuffer(
    length: positions.count * MemoryLayout<UInt32>.stride,
    options: .storageModeShared
)!

_ = try generator.encode3D(
    positions: positionsBuffer,
    count: positions.count,
    output: mortonBuffer,
    options: Morton3DOptions(bitsPerAxis: 10),
    commandQueue: queue,
    waitUntilCompleted: true
)
```

Full per-function API reference (parameters + examples):
- See `Documentation.md` and `Documentation/API/`.

## Integration Modes

### Direct Call

Use when you want the library to create and commit the command buffer.

```swift
_ = try generator.encode2D(
    positions: positions2DBuffer,
    count: count,
    output: morton2DBuffer,
    options: Morton2DOptions(bitsPerAxis: 16),
    commandQueue: queue,
    waitUntilCompleted: true
)

_ = try generator.encode3D(
    positions: positions3DBuffer,
    count: count,
    output: morton3DBuffer,
    options: Morton3DOptions(bitsPerAxis: 10)
) // commandQueue omitted -> internally created
```

### Append to `MTLCommandBuffer`

Use when Morton encoding should be part of your existing GPU frame step.

```swift
let commandBuffer = queue.makeCommandBuffer()!

try generator.encode2D(
    positions: positions2DBuffer,
    count: count2D,
    output: morton2DBuffer,
    options: Morton2DOptions(),
    in: commandBuffer
)

try generator.encode3D(
    positions: positions3DBuffer,
    count: count3D,
    output: morton3DBuffer,
    options: Morton3DOptions(),
    in: commandBuffer
)

commandBuffer.commit()
```

### Append to `MTLComputeCommandEncoder`

Use when you want encoding inside an already-open compute encoder scope.

```swift
let commandBuffer = queue.makeCommandBuffer()!
let encoder = commandBuffer.makeComputeCommandEncoder()!

try generator.encode2D(
    positions: positions2DBuffer,
    count: count2D,
    output: morton2DBuffer,
    options: Morton2DOptions(),
    using: encoder
)

try generator.encode3D(
    positions: positions3DBuffer,
    count: count3D,
    output: morton3DBuffer,
    options: Morton3DOptions(),
    using: encoder
)

encoder.endEncoding()
commandBuffer.commit()
```

## API Matrix

| Functionality | Direct call | Append to command buffer | Append to compute encoder |
|---|---|---|---|
| 2D Morton encoding | `encode2D(..., commandQueue:waitUntilCompleted:)` | `encode2D(..., in:)` | `encode2D(..., using:)` |
| 3D Morton encoding | `encode3D(..., commandQueue:waitUntilCompleted:)` | `encode3D(..., in:)` | `encode3D(..., using:)` |

## Benchmark

Benchmark executable compares GPU Morton encoding against the included pure-Swift CPU reference implementation.

It generates two log-log plots:
- `2D`: x = number of elements, y = median time (ms), CPU vs GPU curves
- `3D`: x = number of elements, y = median time (ms), CPU vs GPU curves

Run:

```bash
swift run MortonBenchmarks --sizes=5000,10000,30000,100000,300000,1000000 --warmup=1 --iterations=4
```

Generated artifacts:
- `Benchmarks/results/benchmark_plot_2d.svg`
- `Benchmarks/results/benchmark_plot_3d.svg`

Latest 2D benchmark graph:

![Benchmark plot 2D](Benchmarks/results/benchmark_plot_2d.svg)

Latest 3D benchmark graph:

![Benchmark plot 3D](Benchmarks/results/benchmark_plot_3d.svg)

## Correctness and Validation

- Test suite: `swift test`
- Includes 2D and 3D coverage across all integration modes.
- Compares GPU output with CPU reference output.
- Public APIs validate:
  - `count` range,
  - bits-per-axis range,
  - input stride/offset constraints,
  - output alignment,
  - buffer capacity,
  - command object device compatibility.

## Production Notes

- Output codes are `UInt32`.
- 2D supports `bitsPerAxis` in `1...16`.
- 3D supports `bitsPerAxis` in `1...10`.
- Positions are normalized by configured bounds and clamped to `[0, 1]` before quantization.
- Encode calls with `count == 0` return without dispatching work.
