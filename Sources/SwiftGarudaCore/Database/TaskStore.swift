import GarudaPostgres
import GarudaSQLite

public enum DatabaseConfig: Sendable {
    case sqlite(path: String)
    case postgres(url: String)
}

private struct Ping: Decodable {
    let ok: Int
}

/// Abstração unificada para persistência de tarefas em SQLite (desenvolvimento/testes)
/// ou PostgreSQL (produção/Docker).
public enum TaskStore: Sendable {
    case sqlite(SQLiteDatabase)
    case postgres(PostgresPool)

    public func close() {
        switch self {
        case .sqlite(let db):
            db.close()
        case .postgres(let pool):
            pool.close()
        }
    }

    public func ping() async throws -> Bool {
        switch self {
        case .sqlite(let db):
            let row = try await db.first(Ping.self, "select 1 as ok")
            return row?.ok == 1
        case .postgres(let pool):
            let row = try await pool.first(Ping.self, "select 1 as ok")
            return row?.ok == 1
        }
    }

    public func listTasks() async throws -> [Task] {
        switch self {
        case .sqlite(let db):
            return try await db.query(Task.self, "select id, title, done from tasks order by id")
        case .postgres(let pool):
            return try await pool.query(Task.self, "select id, title, done from tasks order by id")
        }
    }

    public func getTask(id: Int) async throws -> Task? {
        switch self {
        case .sqlite(let db):
            return try await db.first(Task.self, "select id, title, done from tasks where id = ?", id)
        case .postgres(let pool):
            return try await pool.first(Task.self, "select id, title, done from tasks where id = $1", id)
        }
    }

    public func createTask(title: String, done: Bool) async throws -> Task? {
        switch self {
        case .sqlite(let db):
            return try await db.first(
                Task.self,
                "insert into tasks (title, done) values (?, ?) returning id, title, done",
                title, done)
        case .postgres(let pool):
            return try await pool.first(
                Task.self,
                "insert into tasks (title, done) values ($1, $2) returning id, title, done",
                title, done)
        }
    }

    public func replaceTask(id: Int, title: String, done: Bool) async throws -> Task? {
        switch self {
        case .sqlite(let db):
            return try await db.first(
                Task.self,
                "update tasks set title = ?, done = ? where id = ? returning id, title, done",
                title, done, id)
        case .postgres(let pool):
            return try await pool.first(
                Task.self,
                "update tasks set title = $1, done = $2 where id = $3 returning id, title, done",
                title, done, id)
        }
    }

    public func patchTask(id: Int, title: String?, done: Bool?) async throws -> Task? {
        switch self {
        case .sqlite(let db):
            return try await db.first(
                Task.self,
                "update tasks set title = coalesce(?, title), done = coalesce(?, done) where id = ? returning id, title, done",
                title, done, id)
        case .postgres(let pool):
            return try await pool.first(
                Task.self,
                "update tasks set title = coalesce($1, title), done = coalesce($2, done) where id = $3 returning id, title, done",
                title, done, id)
        }
    }

    public func deleteTask(id: Int) async throws -> Bool {
        switch self {
        case .sqlite(let db):
            return try await db.execute("delete from tasks where id = ?", id) > 0
        case .postgres(let pool):
            return try await pool.execute("delete from tasks where id = $1", id) > 0
        }
    }
}
