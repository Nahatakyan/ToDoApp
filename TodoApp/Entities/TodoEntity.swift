//
//  TodoEntity.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

// MARK: - TodoEntity
struct TodoEntity: Codable, Equatable {
    let id: Int
    var todo: String
    var completed: Bool
    let userId: Int
    var todoDescription: String?
    var createdDate: Date

    init(
        id: Int,
        todo: String,
        completed: Bool,
        userId: Int,
        todoDescription: String? = nil,
        createdDate: Date = Date())
    {
        self.id = id
        self.todo = todo
        self.completed = completed
        self.userId = userId
        self.todoDescription = todoDescription
        self.createdDate = createdDate
    }

    enum CodingKeys: String, CodingKey {
        case id
        case todo
        case completed
        case userId
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        todo = try container.decode(String.self, forKey: .todo)
        completed = try container.decode(Bool.self, forKey: .completed)
        userId = try container.decode(Int.self, forKey: .userId)
        todoDescription = nil
        createdDate = Date()
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(todo, forKey: .todo)
        try container.encode(completed, forKey: .completed)
        try container.encode(userId, forKey: .userId)
    }
}

// MARK: - TodoResponse
struct TodoResponse: Codable {
    let todos: [TodoEntity]
    let total: Int
    let skip: Int
    let limit: Int
}

// MARK: - TodoEntity Extensions
extension TodoEntity {
    var displayDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yy"
        return formatter.string(from: createdDate)
    }

    var statusIcon: String {
        completed ? "checkmark.circle.fill" : "circle"
    }
}
