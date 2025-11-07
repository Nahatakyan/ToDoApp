//
//  TodoListPresenter.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

final class TodoListPresenter {
    // MARK: - Properties
    weak var view: TodoListViewProtocol?
    private let interactor: TodoListInteractorProtocol
    private let router: TodoListRouterProtocol

    private var todos: [TodoEntity] = []
    private var filteredTodos: [TodoEntity] = []
    private var isSearching = false

    // MARK: - Initialization
    init(
        interactor: TodoListInteractorProtocol,
        router: TodoListRouterProtocol
    ) {
        self.interactor = interactor
        self.router = router
    }
    
}

// MARK: - TodoListPresenterProtocol
extension TodoListPresenter: TodoListPresenterProtocol {
    func viewDidLoad() {
        view?.showLoading()
        interactor.loadTodos()
    }

    func didSelectTodo(at index: Int) {
        let todo = isSearching ? filteredTodos[index] : todos[index]
        router.navigateToTodoDetail(with: todo, delegate: self)
    }

    func didTapCreateTodo() {
        router.navigateToCreateTodo(delegate: self)
    }

    func didToggleTodoCompletion(at index: Int) {
        let todo = isSearching ? filteredTodos[index] : todos[index]
        interactor.toggleTodoCompletion(todo: todo)
    }

    func didDeleteTodoPresenter(at index: Int) {
        let todo = isSearching ? filteredTodos[index] : todos[index]
        interactor.deleteTodo(id: todo.id)
    }

    func didSearchTodos(with query: String) {
        isSearching = !query.isEmpty

        if query.isEmpty {
            filteredTodos = []
            view?.showTodos(todos)
        } else {
            interactor.searchTodos(query: query)
        }
    }

    func didCancelSearch() {
        isSearching = false
        filteredTodos = []
        view?.showTodos(todos)
    }
}

// MARK: - TodoListInteractorOutputProtocol
extension TodoListPresenter: TodoListInteractorOutputProtocol {
    func didLoadTodos(_ todos: [TodoEntity]) {
        self.todos = todos
        view?.hideLoading()
        view?.showTodos(todos)
    }

    func didFailToLoadTodos(with error: Error) {
        view?.hideLoading()
        view?.showError(error.localizedDescription)
    }

    func didUpdateTodo(_ todo: TodoEntity, at index: Int) {
        if let todoIndex = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[todoIndex] = todo
        }

        if isSearching {
            guard
                let filteredIndex = filteredTodos.firstIndex(where: { $0.id == todo.id })
            else { return }
            filteredTodos[filteredIndex] = todo
            view?.updateTodo(at: filteredIndex, with: todo)
        } else {
            view?.updateTodo(at: index, with: todo)
        }
    }

    func didDeleteTodoInteractor(at index: Int) {
        if isSearching {
            view?.deleteTodo(at: index)
            todos.removeAll { $0.id == filteredTodos[index].id }
            filteredTodos.remove(at: index)
        } else {
            todos.remove(at: index)
            view?.deleteTodo(at: index)
        }
    }

    func didSearchTodos(_ todos: [TodoEntity]) {
        filteredTodos = todos
        view?.showTodos(todos)
    }
}

// MARK: - TodoDetailDelegate
extension TodoListPresenter: TodoDetailDelegate {
    func didCreateTodo(_ todo: TodoEntity) {
        todos.insert(todo, at: 0)
        view?.showTodos(todos)
    }

    func didUpdateTodo(_ todo: TodoEntity) {
        guard
            let index = todos.firstIndex(where: { $0.id == todo.id })
        else { return }
        todos[index] = todo
        view?.updateTodo(at: index, with: todo)
    }
}
