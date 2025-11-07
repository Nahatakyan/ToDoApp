//
//  ServiceProtocols.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

// MARK: - NetworkServiceProtocol
protocol NetworkServiceProtocol {
    func fetchTodos(completion: @escaping (Result<[TodoEntity], Error>) -> Void)
}

// MARK: - DataPersistenceProtocol
protocol DataPersistenceProtocol {
    var isFirstLaunch: Bool { get }

    func saveTodos(_ todos: [TodoEntity], completion: @escaping (Result<Void, Error>) -> Void)
    func fetchTodos(completion: @escaping (Result<[TodoEntity], Error>) -> Void)
    func createTodo(_ todo: TodoEntity, completion: @escaping (Result<TodoEntity, Error>) -> Void)
    func updateTodo(_ todo: TodoEntity, completion: @escaping (Result<TodoEntity, Error>) -> Void)
    func deleteTodo(id: Int, completion: @escaping (Result<Void, Error>) -> Void)
    func searchTodos(query: String, completion: @escaping (Result<[TodoEntity], Error>) -> Void)
    func setFirstLaunchCompleted()
}

// MARK: - TaskQueueProtocol
protocol TaskQueueProtocol {
    func execute(_ task: @escaping () -> Void, completion: (() -> Void)?)
    func executeAsync(_ task: @escaping () -> Void)
}

// MARK: - AppError
enum AppError: Error, LocalizedError {
    case networkError(String)
    case persistenceError(String)
    case decodingError(String)
    case notFound
    case unknown

    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return "Ошибка сети: \(message)"
        case .persistenceError(let message):
            return "Ошибка хранения: \(message)"
        case .decodingError(let message):
            return "Ошибка декодирования: \(message)"
        case .notFound:
            return "Запись не найдена"
        case .unknown:
            return "Неизвестная ошибка"
        }
    }
}
