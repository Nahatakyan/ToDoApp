//
//  TodoListProtocols.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation
import UIKit

// MARK: - View Protocol
protocol TodoListViewProtocol: AnyObject {
    func showTodos(_ todos: [TodoEntity])
    func showLoading()
    func hideLoading()
    func showError(_ message: String)
    func updateTodo(at index: Int, with todo: TodoEntity)
    func deleteTodo(at index: Int)
}

// MARK: - Presenter Protocol
protocol TodoListPresenterProtocol: AnyObject {
    func viewDidLoad()
    func didSelectTodo(at index: Int)
    func didTapCreateTodo()
    func didToggleTodoCompletion(at index: Int)
    func didDeleteTodoPresenter(at index: Int)
    func didSearchTodos(with query: String)
    func didCancelSearch()
}

// MARK: - Interactor Protocol
protocol TodoListInteractorProtocol: AnyObject {
    var presenter: TodoListInteractorOutputProtocol? { get set }
    
    func loadTodos()
    func toggleTodoCompletion(todo: TodoEntity)
    func deleteTodo(id: Int)
    func searchTodos(query: String)
}

// MARK: - Interactor Output Protocol
protocol TodoListInteractorOutputProtocol: AnyObject {
    func didLoadTodos(_ todos: [TodoEntity])
    func didFailToLoadTodos(with error: Error)
    func didUpdateTodo(_ todo: TodoEntity, at index: Int)
    func didDeleteTodoInteractor(at index: Int)
    func didSearchTodos(_ todos: [TodoEntity])
}

// MARK: - Router Protocol
protocol TodoListRouterProtocol: AnyObject {
    static func createModule() -> UIViewController
    
    func navigateToTodoDetail(with todo: TodoEntity, delegate: TodoDetailDelegate)
    func navigateToCreateTodo(delegate: TodoDetailDelegate)
}

// MARK: - Todo Detail Delegate
protocol TodoDetailDelegate: AnyObject {
    func didCreateTodo(_ todo: TodoEntity)
    func didUpdateTodo(_ todo: TodoEntity)
}
