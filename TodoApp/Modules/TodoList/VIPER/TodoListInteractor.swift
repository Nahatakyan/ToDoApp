//
//  TodoListInteractor.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

final class TodoListInteractor {
    // MARK: - Properties
    weak var presenter: TodoListInteractorOutputProtocol?

    private let networkService: NetworkServiceProtocol
    private let persistenceService: DataPersistenceProtocol
    private let taskQueue: TaskQueueProtocol

    private var todos: [TodoEntity] = []

    // MARK: - Initialization
    init(
        networkService: NetworkServiceProtocol,
        persistenceService: DataPersistenceProtocol,
        taskQueue: TaskQueueProtocol
    ) {
        self.networkService = networkService
        self.persistenceService = persistenceService
        self.taskQueue = taskQueue
    }
}

// MARK: - Actions
private extension TodoListInteractor {
    func loadTodosFromAPI() {
        networkService.fetchTodos { [weak self] result in
            guard let self else { return }

            switch result {
            case .success(let todos):
                self.saveTodosToStorage(todos)
            case .failure(let error):
                DispatchQueue.main.async {
                    self.presenter?.didFailToLoadTodos(with: error)
                }
            }
        }
    }

    func saveTodosToStorage(_ todos: [TodoEntity]) {
        persistenceService.saveTodos(todos) { [weak self] result in
            guard let self else { return }

            switch result {
            case .success:
                self.persistenceService.setFirstLaunchCompleted()
                self.loadTodosFromStorage()
            case .failure(let error):
                DispatchQueue.main.async {
                    self.presenter?.didFailToLoadTodos(with: error)
                }
            }
        }
    }

    func loadTodosFromStorage() {
        persistenceService.fetchTodos { [weak self] result in
            guard let self else { return }

            switch result {
            case .success(let todos):
                self.todos = todos
                DispatchQueue.main.async {
                    self.presenter?.didLoadTodos(todos)
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self.presenter?.didFailToLoadTodos(with: error)
                }
            }
        }
    }
}

// MARK: - TodoListInteractorProtocol
extension TodoListInteractor: TodoListInteractorProtocol {
    func loadTodos() {
        taskQueue.execute({ [weak self] in
            guard let self else { return }

            if self.persistenceService.isFirstLaunch {
                self.loadTodosFromAPI()
            } else {
                self.loadTodosFromStorage()
            }
        }, completion: nil)
    }

    func toggleTodoCompletion(todo: TodoEntity) {
        taskQueue.execute({ [weak self] in
            guard let self else { return }

            var updatedTodo = todo
            updatedTodo.completed.toggle()

            self.persistenceService.updateTodo(updatedTodo) { [weak self] result in
                guard let self else { return }

                switch result {
                case .success(let todo):
                    guard
                        let index = self.todos.firstIndex(where: { $0.id == todo.id })
                    else { break }
                    self.todos[index] = todo
                    self.presenter?.didUpdateTodo(todo, at: index)
                case .failure(let error):
                    self.presenter?.didFailToLoadTodos(with: error)
                }
            }
        }, completion: nil)
    }

    func deleteTodo(id: Int) {
        taskQueue.execute({ [weak self] in
            guard let self else { return }

            self.persistenceService.deleteTodo(id: id) { [weak self] result in
                guard let self else { return }

                switch result {
                case .success:
                    guard
                        let index = self.todos.firstIndex(where: { $0.id == id })
                    else { break }
                    self.todos.remove(at: index)
                    self.presenter?.didDeleteTodoInteractor(at: index)
                case .failure(let error):
                    self.presenter?.didFailToLoadTodos(with: error)
                }
            }
        }, completion: nil)
    }

    func searchTodos(query: String) {
        guard
            !query.isEmpty
        else {
            presenter?.didSearchTodos(todos)
            return
        }

        taskQueue.execute({ [weak self] in
            guard let self else { return }

            self.persistenceService.searchTodos(query: query) { [weak self] result in
                guard let self = self else { return }

                switch result {
                case .success(let todos):
                    self.presenter?.didSearchTodos(todos)
                case .failure(let error):
                    self.presenter?.didFailToLoadTodos(with: error)
                }
            }
        }, completion: nil)
    }
}
