import Foundation

struct BenchmarkConfiguration {
    var warmupIterations: Int
    var measurementIterations: Int
    var sizes: [Int]

    static let `default` = BenchmarkConfiguration(
        warmupIterations: 2,
        measurementIterations: 8,
        sizes: [10_000, 100_000, 1_000_000]
    )

    static func parse(arguments: [String]) -> BenchmarkConfiguration {
        var config = BenchmarkConfiguration.default

        for argument in arguments.dropFirst() {
            if let value = argument.value(prefix: "--warmup=") {
                config.warmupIterations = max(0, Int(value) ?? config.warmupIterations)
                continue
            }

            if let value = argument.value(prefix: "--iterations=") {
                config.measurementIterations = max(1, Int(value) ?? config.measurementIterations)
                continue
            }

            if let value = argument.value(prefix: "--sizes=") {
                let parsedSizes = value
                    .split(separator: ",")
                    .compactMap { Int($0) }
                    .filter { $0 > 0 }

                if !parsedSizes.isEmpty {
                    config.sizes = parsedSizes
                }
            }
        }

        return config
    }
}

private extension String {
    func value(prefix: String) -> String? {
        guard hasPrefix(prefix) else {
            return nil
        }

        return String(dropFirst(prefix.count))
    }
}
