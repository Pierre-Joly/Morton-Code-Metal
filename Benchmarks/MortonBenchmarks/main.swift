import Foundation

let configuration = BenchmarkConfiguration.parse(arguments: CommandLine.arguments)

do {
    try BenchmarkRunner.run(configuration: configuration)
} catch {
    fputs("Benchmark failed: \(error)\n", stderr)
    exit(1)
}
