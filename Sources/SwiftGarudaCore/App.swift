#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#elseif os(Windows)
import ucrt
#endif
import GarudaSQLite

public struct Health: Codable, Equatable, Sendable {
    public let status: String
    public let database: String

    public init(status: String, database: String) {
        self.status = status
        self.database = database
    }
}

private struct Ping: Decodable {
    let ok: Int
}

/// Garante que o diretório pai do arquivo SQLite exista antes de abrir o banco.
private func ensureParentDirectory(for path: String) {
    guard path != ":memory:",
          let lastSlash = path.lastIndex(of: "/") else {
        return
    }
    let directory = String(path[..<lastSlash])
    guard !directory.isEmpty else { return }

    var current = directory.hasPrefix("/") ? "/" : ""
    for part in directory.split(separator: "/") {
        if !current.isEmpty && !current.hasSuffix("/") {
            current.append("/")
        }
        current.append(contentsOf: part)
        #if os(Windows)
        _ = _mkdir(current)
        #else
        _ = mkdir(current, 0o755)
        #endif
    }
}

/// Constrói a aplicação Garuda configurada com SQLite, health check e rotas de tarefas.
/// Use `:memory:` em testes para isolar o banco por execução.
public func makeApp(databasePath: String = "data/app.db") -> Application {
    let app = Application()

    app.state { _ in
        ensureParentDirectory(for: databasePath)
        let db = try SQLiteDatabase(SQLiteConfiguration(path: databasePath))
        try await db.migrate(appMigrations)
        return db
    } shutdown: { db in
        db.close()
    }

    app.get("/health") { (db: State<SQLiteDatabase>) async throws in
        guard let ping = try await db.value.first(Ping.self, "select 1 as ok"),
              ping.ok == 1 else {
            throw HTTPError(.serviceUnavailable, "database check failed")
        }
        return JSON(Health(status: "ok", database: "up"))
    }

    app.nest("/tasks", taskRoutes())
    return app
}
