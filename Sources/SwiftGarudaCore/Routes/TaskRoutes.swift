import Garuda

/// Rotas CRUD de tarefas, montadas em `/tasks`.
public func taskRoutes() -> Router {
    let router = Router()

    // LIST: GET /tasks
    router.get("") { (store: State<TaskStore>) async throws in
        JSON(try await store.value.listTasks())
    }

    // READ: GET /tasks/:id
    router.get("/:id") { (id: Path<Int>, store: State<TaskStore>) async throws in
        guard let task = try await store.value.getTask(id: id.value) else {
            throw HTTPError(.notFound, "task \(id.value) not found")
        }
        return JSON(task)
    }

    // CREATE: POST /tasks
    router.post("") { (body: Body<TaskInput>, store: State<TaskStore>) async throws in
        let title = body.value.title.trimmingWhitespace()
        let done = body.value.done ?? false
        guard let task = try await store.value.createTask(title: title, done: done) else {
            throw HTTPError(.internalServerError, "failed to create task")
        }
        return JSON(task, status: .created)
    }

    // REPLACE: PUT /tasks/:id
    router.put("/:id") { (id: Path<Int>, body: Body<TaskInput>, store: State<TaskStore>) async throws in
        let title = body.value.title.trimmingWhitespace()
        let done = body.value.done ?? false
        guard let task = try await store.value.replaceTask(id: id.value, title: title, done: done) else {
            throw HTTPError(.notFound, "task \(id.value) not found")
        }
        return JSON(task)
    }

    // PARTIAL UPDATE: PATCH /tasks/:id
    router.patch("/:id") { (id: Path<Int>, body: Body<TaskPatch>, store: State<TaskStore>) async throws in
        let title = body.value.title?.trimmingWhitespace()
        guard let task = try await store.value.patchTask(id: id.value, title: title, done: body.value.done) else {
            throw HTTPError(.notFound, "task \(id.value) not found")
        }
        return JSON(task)
    }

    // DELETE: DELETE /tasks/:id
    router.delete("/:id") { (id: Path<Int>, store: State<TaskStore>) async throws in
        guard try await store.value.deleteTask(id: id.value) else {
            throw HTTPError(.notFound, "task \(id.value) not found")
        }
        return HTTPStatus.noContent
    }

    return router
}
