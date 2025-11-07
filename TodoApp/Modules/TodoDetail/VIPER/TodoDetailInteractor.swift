//
//  TodoDetailInteractor.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

final class TodoDetailInteractor {
    // MARK: - Properties
    weak var presenter: TodoDetailInteractorOutputProtocol?

    private let persistenceService: DataPersistenceProtocol
    private let taskQueue: TaskQueueProtocol

    // MARK: - Initialization
    init(
        persistenceService: DataPersistenceProtocol,
        taskQueue: TaskQueueProtocol
    ) {
        self.persistenceService = persistenceService
        self.taskQueue = taskQueue
    }
}

// MARK: - TodoDetailInteractorProtocol
extension TodoDetailInteractor: TodoDetailInteractorProtocol {
    func createTodo(title: String, description: String) {
        taskQueue.execute({ [weak self] in
            guard let self = self else { return }

            let newTodo = TodoEntity(
                id: Int(Date().timeIntervalSince1970),
                todo: title,
                completed: false,
                userId: 1,
                todoDescription: description,
                createdDate: Date()
            )

            self.persistenceService.createTodo(newTodo) { [weak self] result in
                guard let self = self else { return }
                switch result {
                case .success(let todo):
                    self.presenter?.didCreateTodo(todo)
                case .failure(let error):
                    self.presenter?.didFailWithError(error)
                }
            }
        }, completion: nil)
    }

    func updateTodo(_ todo: TodoEntity, title: String, description: String) {
        taskQueue.execute({ [weak self] in
            guard let self = self else { return }

            var updatedTodo = todo
            updatedTodo.todo = title
            updatedTodo.todoDescription = description

            self.persistenceService.updateTodo(updatedTodo) { [weak self] result in
                guard let self = self else { return }
                switch result {
                case .success(let todo):
                    self.presenter?.didUpdateTodo(todo)
                case .failure(let error):
                    self.presenter?.didFailWithError(error)
                }
            }
        }, completion: nil)
    }
}
