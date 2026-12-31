import GarudaSQLite

private let taskColumns = "id, title, done"

/// Rotas CRUD de tarefas, montadas em `/tasks`.
public func taskRoutes() -> Router {
    let router = Router()

    // LIST: GET /tasks
    router.get("") { (db: State<SQLiteDatabase>) async throws in
        JSON(try await db.value.query(
            Task.self,
            "select \(taskColumns) from tasks order by id"))
    }

    // READ: GET /tasks/:id
    router.get("/:id") { (id: Path<Int>, db: State<SQLiteDatabase>) async throws in
        guard let task = try await db.value.first(
            Task.self,
            "select \(taskColumns) from tasks where id = ?", id.value)
        else {
            throw HTTPError(.notFound, "task \(id.value) not found")
        }
        return JSON(task)
    }

    // CREATE: POST /tasks
    router.post("") { (body: Body<TaskInput>, db: State<SQLiteDatabase>) async throws in
        let title = body.value.title.trimmingWhitespace()
        let done = body.value.done ?? false
        guard let task = try await db.value.first(
            Task.self,
            "insert into tasks (title, done) values (?, ?) returning \(taskColumns)",
            title, done)
        else {
            throw HTTPError(.internalServerError, "failed to create task")
        }
        return JSON(task, status: .created)
    }

    // REPLACE: PUT /tasks/:id
    router.put("/:id") { (id: Path<Int>, body: Body<TaskInput>, db: State<SQLiteDatabase>) async throws in
        let title = body.value.title.trimmingWhitespace()
        let done = body.value.done ?? false
        guard let task = try await db.value.first(
            Task.self,
            "update tasks set title = ?, done = ? where id = ? returning \(taskColumns)",
            title, done, id.value)
        else {
            throw HTTPError(.notFound, "task \(id.value) not found")
        }
        return JSON(task)
    }

    // PARTIAL UPDATE: PATCH /tasks/:id
    router.patch("/:id") { (id: Path<Int>, body: Body<TaskPatch>, db: State<SQLiteDatabase>) async throws in
        let title = body.value.title?.trimmingWhitespace()
        guard let task = try await db.value.first(
            Task.self,
            "update tasks set title = coalesce(?, title), done = coalesce(?, done) where id = ? returning \(taskColumns)",
            title, body.value.done, id.value)
        else {
            throw HTTPError(.notFound, "task \(id.value) not found")
        }
        return JSON(task)
    }

    // DELETE: DELETE /tasks/:id
    router.delete("/:id") { (id: Path<Int>, db: State<SQLiteDatabase>) async throws in
        let changed = try await db.value.execute(
            "delete from tasks where id = ?", id.value)
        guard changed > 0 else {
            throw HTTPError(.notFound, "task \(id.value) not found")
        }
        return HTTPStatus.noContent
    }

    return router
}
