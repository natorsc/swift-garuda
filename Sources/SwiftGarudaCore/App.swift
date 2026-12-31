#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#elseif os(Windows)
import ucrt
#endif
import GarudaPostgres
import GarudaSQLite

public struct Health: Codable, Equatable, Sendable {
    public let status: String
    public let database: String

    public init(status: String, database: String) {
        self.status = status
        self.database = database
    }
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

/// Constrói a aplicação Garuda com SQLite (desenvolvimento/testes) ou PostgreSQL (produção).
public func makeApp(database: DatabaseConfig = .sqlite(path: "data/app.db")) -> Application {
    let app = Application()

    app.state { _ in
        switch database {
        case .sqlite(let path):
            ensureParentDirectory(for: path)
            let db = try SQLiteDatabase(SQLiteConfiguration(path: path))
            try await db.migrate(sqliteMigrations)
            return TaskStore.sqlite(db)

        case .postgres(let url):
            let pool = PostgresPool(try PostgresConfiguration(url: url))
            try await pool.migrate(postgresMigrations)
            return TaskStore.postgres(pool)
        }
    } shutdown: { store in
        store.close()
    }

    app.get("/health") { (store: State<TaskStore>) async throws in
        guard try await store.value.ping() else {
            throw HTTPError(.serviceUnavailable, "database check failed")
        }
        return JSON(Health(status: "ok", database: "up"))
    }

    app.nest("/tasks", taskRoutes())
    return app
}

/// Sobrecarga conveniente para testes ou uso direto com caminho SQLite.
public func makeApp(databasePath: String) -> Application {
    makeApp(database: .sqlite(path: databasePath))
}
