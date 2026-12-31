import Garuda

// Sem `import Foundation`: o Garuda não usa.

public struct Task: Codable, Equatable, Sendable {
    public let id: Int
    public var title: String
    public var done: Bool

    public init(id: Int, title: String, done: Bool) {
        self.id = id
        self.title = title
        self.done = done
    }
}

public struct TaskInput: Decodable, Sendable, Validated {
    public var title: String
    public var done: Bool?

    public func validate(_ check: inout Validation) {
        check.notEmpty("title", title)
        check.length("title", title, atMost: 200)
    }
}

public struct TaskPatch: Decodable, Sendable, Validated {
    public var title: String?
    public var done: Bool?

    public func validate(_ check: inout Validation) {
        check.notEmpty("title", title)
        check.length("title", title, atMost: 200)
    }
}
