#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#elseif os(Windows)
import ucrt
#endif
import SwiftGarudaCore

private func env(_ name: String) -> String? {
    guard let raw = getenv(name) else { return nil }
    let value = String(cString: raw)
    return value.isEmpty ? nil : value
}

@main
struct SwiftGaruda {
    static func main() {
        let database: DatabaseConfig
        if let databaseURL = env("DATABASE_URL") {
            database = .postgres(url: databaseURL)
        } else {
            database = .sqlite(path: env("DATABASE_PATH") ?? "data/app.db")
        }

        let app = makeApp(database: database)

        var arguments = CommandLine.arguments
        if !arguments.contains("--static-dir") {
            arguments.append(contentsOf: ["--static-dir", "/app=Public"])
        }
        if !arguments.contains("--static-index") {
            arguments.append("--static-index")
        }

        app.run(arguments: arguments)
    }
}
