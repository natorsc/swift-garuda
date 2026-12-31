#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#elseif os(Windows)
import ucrt
#endif
import SwiftGarudaCore

@main
struct SwiftGaruda {
    static func main() {
        let databasePath = getenv("DATABASE_PATH").map { String(cString: $0) } ?? "data/app.db"
        let app = makeApp(databasePath: databasePath)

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
