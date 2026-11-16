import GarudaSQLite

extension Application {
    func registerTaskRoutes() {

        // LIST: GET /tasks
        get("/tasks") { (db: State<SQLiteDatabase>) async throws in
            JSON(try await db.value.query(
                TodoTask.self,
                "select id, title, done from tasks order by id"))
        }

        // READ: GET /tasks/:id
        get("/tasks/:id") { (id: Path<Int>, db: State<SQLiteDatabase>) async throws in
            guard let task = try await db.value.first(
                TodoTask.self,
                "select id, title, done from tasks where id = ?", id.value)
            else {
                throw HTTPError(.notFound, "task \(id.value) not found")
            }
            return JSON(task)
        }

        // CREATE: POST /tasks
        post("/tasks") { (body: Body<TaskInput>, db: State<SQLiteDatabase>) async throws in
            let done = body.value.done ?? false
            let result = try await db.value.rows(
                "insert into tasks (title, done) values (?, ?)",
                body.value.title, done)
            let task = TodoTask(id: Int(result.lastInsertRowID),
                                title: body.value.title, done: done)
            return JSON(task, status: .created)
        }

        // UPDATE: PUT /tasks/:id
        put("/tasks/:id") { (id: Path<Int>, body: Body<TaskInput>, db: State<SQLiteDatabase>) async throws in
            let done = body.value.done ?? false
            let changed = try await db.value.execute(
                "update tasks set title = ?, done = ? where id = ?",
                body.value.title, done, id.value)
            guard changed > 0 else {
                throw HTTPError(.notFound, "task \(id.value) not found")
            }
            return JSON(TodoTask(id: id.value, title: body.value.title, done: done))
        }

        // DELETE: DELETE /tasks/:id
        delete("/tasks/:id") { (id: Path<Int>, db: State<SQLiteDatabase>) async throws in
            let changed = try await db.value.execute(
                "delete from tasks where id = ?", id.value)
            guard changed > 0 else {
                throw HTTPError(.notFound, "task \(id.value) not found")
            }
            return HTTPStatus.noContent
        }
    }
}
