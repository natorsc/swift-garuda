import Garuda

// Sem `import Foundation`: o Garuda não usa.

struct TodoTask: Codable, Sendable {
    let id: Int
    var title: String
    var done: Bool
}

struct TaskInput: Decodable, Sendable, Validated {
    var title: String
    var done: Bool?

    func validate(_ check: inout Validation) {
        check.notEmpty("title", title)
    }
}
