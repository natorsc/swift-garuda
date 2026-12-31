import Testing
import GarudaTesting
import SwiftGarudaCore

@Suite("SwiftGaruda API")
struct SwiftGarudaTests {
    @Test func routeAndStateConfigurationHasNoProblems() {
        let app = makeApp(databasePath: ":memory:")
        #expect(app.problems().isEmpty)
    }

    @Test func healthCheckReturnsUp() throws {
        let client = makeApp(databasePath: ":memory:").test
        let response = try client.get("/health")
        #expect(response.status == .ok)
        #expect(try response.json(Health.self) == Health(status: "ok", database: "up"))
    }

    @Test func createReadUpdatePatchDelete() throws {
        let client = makeApp(databasePath: ":memory:").test

        // Lista inicialmente vazia
        #expect(try client.get("/tasks").json([Task].self).isEmpty)

        // Criação com espaços extras deve ser normalizada via trim
        let created = try client.post("/tasks", body: #"{"title":"  Estudar Garuda 2.2  "}"#)
        #expect(created.status == .created)
        let task = try created.json(Task.self)
        #expect(task == Task(id: 1, title: "Estudar Garuda 2.2", done: false))

        // Leitura por ID e listagem
        #expect(try client.get("/tasks/1").json(Task.self) == task)
        #expect(try client.get("/tasks").json([Task].self) == [task])
        #expect(try client.get("/tasks/999").status == .notFound)

        // Atualização parcial (PATCH) apenas do status
        let patched = try client.patch("/tasks/1", body: #"{"done":true}"#)
        #expect(patched.status == .ok)
        #expect(try patched.json(Task.self) == Task(id: 1, title: "Estudar Garuda 2.2", done: true))

        // Substituição completa (PUT)
        let replaced = try client.put("/tasks/1", body: #"{"title":"  Publicar projeto  ","done":false}"#)
        #expect(replaced.status == .ok)
        #expect(try replaced.json(Task.self) == Task(id: 1, title: "Publicar projeto", done: false))

        // Remoção (DELETE)
        #expect(try client.delete("/tasks/1").status == .noContent)
        #expect(try client.delete("/tasks/1").status == .notFound)
        #expect(try client.get("/tasks/1").status == .notFound)
    }

    @Test func invalidInputReturnsExpectedStatus() throws {
        let client = makeApp(databasePath: ":memory:").test

        // Título em branco -> 422 com nome do campo
        let blank = try client.post("/tasks", body: #"{"title":"   "}"#)
        #expect(blank.status == .unprocessableContent)
        #expect(blank.text.contains(#""field":"title""#))

        // Título acima de 200 caracteres -> 422
        let longTitle = String(repeating: "a", count: 201)
        let tooLong = try client.post("/tasks", body: "{\"title\":\"\(longTitle)\"}")
        #expect(tooLong.status == .unprocessableContent)

        // JSON inválido para o tipo esperado -> 400
        let malformed = try client.post("/tasks", body: #"{"done":true}"#)
        #expect(malformed.status == .badRequest)
    }
}
