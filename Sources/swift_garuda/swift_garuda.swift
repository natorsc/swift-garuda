import GarudaSQLite

struct Health: Encodable {
    let status: String
    let database: String
}

struct Ping: Decodable {
    let ok: Int
}

@main
struct SwiftGaruda {
    static func main() {
        let app = Application()

        app.state { _ in
            let db = try SQLiteDatabase(SQLiteConfiguration(path: "data/app.db"))
            try await db.migrate(appMigrations)   // cria a tabela na primeira vez
            return db
        }

        app.get("/health") { (db: State<SQLiteDatabase>) async throws in
            guard let ping = try await db.value.first(Ping.self, "select 1 as ok"),
                  ping.ok == 1 else {
                throw HTTPError(.serviceUnavailable, "database check failed")
            }
            return JSON(Health(status: "ok", database: "up"))
        }

        app.registerTaskRoutes()
        app.run(arguments: CommandLine.arguments + [
            "--static-dir", "/app=Public",   // URL /app/... serve a pasta Public/
            "--static-index",                // /app/ responde com o index.html
        ])
    }
}
