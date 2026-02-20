import Foundation

enum BenchmarkPlotWriter {
    static func writeLogLogPlots(
        directory: URL,
        deviceName: String,
        twoD: [BenchmarkPoint],
        threeD: [BenchmarkPoint]
    ) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let sorted2D = twoD.sorted { $0.count < $1.count }
        let sorted3D = threeD.sorted { $0.count < $1.count }

        let svg2D = buildSVG(dimensionLabel: "2D", deviceName: deviceName, points: sorted2D)
        let svg3D = buildSVG(dimensionLabel: "3D", deviceName: deviceName, points: sorted3D)

        try svg2D.write(to: directory.appending(path: "benchmark_plot_2d.svg"), atomically: true, encoding: .utf8)
        try svg3D.write(to: directory.appending(path: "benchmark_plot_3d.svg"), atomically: true, encoding: .utf8)
    }

    private static func buildSVG(
        dimensionLabel: String,
        deviceName: String,
        points: [BenchmarkPoint]
    ) -> String {
        let width: Double = 1000
        let height: Double = 560
        let marginLeft: Double = 92
        let marginRight: Double = 28
        let marginTop: Double = 84
        let marginBottom: Double = 64

        let plotWidth = width - marginLeft - marginRight
        let plotHeight = height - marginTop - marginBottom

        let counts = points.map { Double($0.count) }
        let times = points.flatMap { [$0.cpuMedianMs, $0.gpuMedianMs] }.filter { $0 > 0 }

        guard
            var minCount = counts.min(),
            var maxCount = counts.max(),
            var minTime = times.min(),
            var maxTime = times.max()
        else {
            return emptyPlotSVG(dimensionLabel: dimensionLabel, deviceName: deviceName)
        }

        if minCount == maxCount {
            minCount = max(1, minCount / 10)
            maxCount *= 10
        }

        if minTime == maxTime {
            minTime = max(0.000_001, minTime / 10)
            maxTime *= 10
        }

        let minCountLog = log10(minCount)
        let maxCountLog = log10(maxCount)
        let minTimeLog = log10(minTime)
        let maxTimeLog = log10(maxTime)

        let xTicks = visibleTicks(
            ticks: decadeTicks(minExponent: Int(floor(minCountLog)), maxExponent: Int(ceil(maxCountLog))),
            minValue: minCount,
            maxValue: maxCount
        )
        let yTicks = visibleTicks(
            ticks: decadeTicks(minExponent: Int(floor(minTimeLog)), maxExponent: Int(ceil(maxTimeLog))),
            minValue: minTime,
            maxValue: maxTime
        )

        func xPosition(_ count: Double) -> Double {
            let t = (log10(count) - minCountLog) / max(0.000_001, maxCountLog - minCountLog)
            return marginLeft + t * plotWidth
        }

        func yPosition(_ timeMs: Double) -> Double {
            let t = (log10(timeMs) - minTimeLog) / max(0.000_001, maxTimeLog - minTimeLog)
            return marginTop + (1 - t) * plotHeight
        }

        let cpuCurve = path(for: points.map { ($0.count, $0.cpuMedianMs) }, x: xPosition, y: yPosition)
        let gpuCurve = path(for: points.map { ($0.count, $0.gpuMedianMs) }, x: xPosition, y: yPosition)

        let cpuPoints = circleMarks(for: points.map { ($0.count, $0.cpuMedianMs) }, x: xPosition, y: yPosition, colorClass: "cpu")
        let gpuPoints = circleMarks(for: points.map { ($0.count, $0.gpuMedianMs) }, x: xPosition, y: yPosition, colorClass: "gpu")

        let xGrid = xTicks.map { tick -> String in
            let x = xPosition(tick)
            return "<line class=\"grid\" x1=\"\(fmt(x))\" y1=\"\(fmt(marginTop))\" x2=\"\(fmt(x))\" y2=\"\(fmt(height - marginBottom))\" />"
        }.joined(separator: "\n")

        let yGrid = yTicks.map { tick -> String in
            let y = yPosition(tick)
            return "<line class=\"grid\" x1=\"\(fmt(marginLeft))\" y1=\"\(fmt(y))\" x2=\"\(fmt(width - marginRight))\" y2=\"\(fmt(y))\" />"
        }.joined(separator: "\n")

        let xLabels = xTicks.map { tick -> String in
            let x = xPosition(tick)
            return "<text class=\"axis-label\" x=\"\(fmt(x))\" y=\"\(fmt(height - marginBottom + 20))\" text-anchor=\"middle\">\(formatCountLabel(tick))</text>"
        }.joined(separator: "\n")

        let yLabels = yTicks.map { tick -> String in
            let y = yPosition(tick)
            return "<text class=\"axis-label\" x=\"\(fmt(marginLeft - 10))\" y=\"\(fmt(y + 4))\" text-anchor=\"end\">\(formatTimeLabel(tick))</text>"
        }.joined(separator: "\n")

        return """
<svg xmlns="http://www.w3.org/2000/svg" width="\(Int(width))" height="\(Int(height))" viewBox="0 0 \(Int(width)) \(Int(height))" role="img" aria-labelledby="title desc">
  <title id="title">MortonCodeMetal \(dimensionLabel) Benchmark</title>
  <desc id="desc">Log-log chart: x is element count, y is median time in milliseconds. Curves compare CPU reference and GPU Metal implementation.</desc>

  <style>
    .bg { fill: #ffffff; }
    .title { font: 700 24px -apple-system, BlinkMacSystemFont, \"Segoe UI\", sans-serif; fill: #111827; }
    .subtitle { font: 13px -apple-system, BlinkMacSystemFont, \"Segoe UI\", sans-serif; fill: #4b5563; }
    .axis-label { font: 12px -apple-system, BlinkMacSystemFont, \"Segoe UI\", sans-serif; fill: #374151; }
    .grid { stroke: #e5e7eb; stroke-width: 1; }
    .axis { stroke: #9ca3af; stroke-width: 1.2; }
    .cpu { stroke: #f97316; fill: #f97316; }
    .gpu { stroke: #0ea5e9; fill: #0ea5e9; }
    .curve { fill: none; stroke-width: 2.5; }
    .legend { font: 12px -apple-system, BlinkMacSystemFont, \"Segoe UI\", sans-serif; fill: #374151; }
  </style>

  <rect class="bg" x="0" y="0" width="\(Int(width))" height="\(Int(height))" />

  <text class="title" x="24" y="38">MortonCodeMetal Benchmark \(dimensionLabel)</text>
  <text class="subtitle" x="24" y="60">Device: \(escape(deviceName)) · log-log scale (x: elements, y: median time ms)</text>

  <rect x="24" y="70" width="12" height="12" rx="2" fill="#f97316" />
  <text class="legend" x="42" y="80">CPU (Swift reference)</text>
  <rect x="220" y="70" width="12" height="12" rx="2" fill="#0ea5e9" />
  <text class="legend" x="238" y="80">GPU (Metal kernels)</text>

  \(xGrid)
  \(yGrid)

  <line class="axis" x1="\(fmt(marginLeft))" y1="\(fmt(height - marginBottom))" x2="\(fmt(width - marginRight))" y2="\(fmt(height - marginBottom))" />
  <line class="axis" x1="\(fmt(marginLeft))" y1="\(fmt(marginTop))" x2="\(fmt(marginLeft))" y2="\(fmt(height - marginBottom))" />

  \(xLabels)
  \(yLabels)

  <text class="axis-label" x="\(fmt(marginLeft + plotWidth / 2))" y="\(fmt(height - 14))" text-anchor="middle">Number of elements (N)</text>
  <text class="axis-label" x="18" y="\(fmt(marginTop + plotHeight / 2))" transform="rotate(-90 18 \(fmt(marginTop + plotHeight / 2)))" text-anchor="middle">Median time (ms)</text>

  <path class="curve cpu" d="\(cpuCurve)" />
  <path class="curve gpu" d="\(gpuCurve)" />

  \(cpuPoints)
  \(gpuPoints)
</svg>
"""
    }

    private static func decadeTicks(minExponent: Int, maxExponent: Int) -> [Double] {
        guard minExponent <= maxExponent else {
            return []
        }

        return (minExponent...maxExponent).map { pow(10, Double($0)) }
    }

    private static func visibleTicks(
        ticks: [Double],
        minValue: Double,
        maxValue: Double
    ) -> [Double] {
        var filtered = ticks.filter { $0 >= minValue && $0 <= maxValue }

        if filtered.isEmpty {
            filtered = [minValue, maxValue]
        } else {
            if !filtered.contains(where: { abs($0 - minValue) <= 1e-12 }) {
                filtered.insert(minValue, at: 0)
            }
            if !filtered.contains(where: { abs($0 - maxValue) <= 1e-12 }) {
                filtered.append(maxValue)
            }
        }

        return filtered.sorted()
    }

    private static func path(
        for points: [(count: Int, timeMs: Double)],
        x: (Double) -> Double,
        y: (Double) -> Double
    ) -> String {
        guard !points.isEmpty else {
            return ""
        }

        let segments = points.map { point -> String in
            let px = x(Double(point.count))
            let py = y(point.timeMs)
            return "\(fmt(px)) \(fmt(py))"
        }

        let first = segments[0]
        let rest = segments.dropFirst().joined(separator: " L ")
        return rest.isEmpty ? "M \(first)" : "M \(first) L \(rest)"
    }

    private static func circleMarks(
        for points: [(count: Int, timeMs: Double)],
        x: (Double) -> Double,
        y: (Double) -> Double,
        colorClass: String
    ) -> String {
        points.map { point in
            let px = x(Double(point.count))
            let py = y(point.timeMs)
            return "<circle class=\"\(colorClass)\" cx=\"\(fmt(px))\" cy=\"\(fmt(py))\" r=\"3.8\" />"
        }.joined(separator: "\n")
    }

    private static func formatCountLabel(_ value: Double) -> String {
        if value >= 1_000_000 {
            return String(format: "%.0fM", value / 1_000_000)
        }
        if value >= 1_000 {
            return String(format: "%.0fk", value / 1_000)
        }

        return String(format: "%.0f", value)
    }

    private static func formatTimeLabel(_ value: Double) -> String {
        if value < 1 {
            return String(format: "%.3f", value)
        }
        if value < 10 {
            return String(format: "%.2f", value)
        }
        if value < 100 {
            return String(format: "%.1f", value)
        }

        return String(format: "%.0f", value)
    }

    private static func emptyPlotSVG(dimensionLabel: String, deviceName: String) -> String {
        """
<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="560" viewBox="0 0 1000 560" role="img" aria-labelledby="title desc">
  <title id="title">MortonCodeMetal \(dimensionLabel) Benchmark</title>
  <desc id="desc">No data available.</desc>
  <rect x="0" y="0" width="1000" height="560" fill="#ffffff" />
  <text x="24" y="38" font-size="24" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif" font-weight="700" fill="#111827">MortonCodeMetal Benchmark \(dimensionLabel)</text>
  <text x="24" y="62" font-size="13" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif" fill="#4b5563">Device: \(escape(deviceName))</text>
  <text x="24" y="100" font-size="14" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif" fill="#374151">No benchmark points available.</text>
</svg>
"""
    }

    private static func fmt(_ value: Double) -> String {
        String(format: "%.3f", value)
    }

    private static func escape(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }
}
