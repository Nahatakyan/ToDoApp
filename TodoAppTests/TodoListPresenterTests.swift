//
//  TodoListPresenterTests.swift
//  TodoAppTests
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

@testable import TodoApp
import XCTest
import UIKit

// MARK: - Mock Classes
final class MockTodoListView: TodoListViewProtocol {
    var presenter: (any TodoListPresenterProtocol)?

    var showTodosCalled = false
    var showLoadingCalled = false
    var hideLoadingCalled = false
    var showErrorCalled = false
    var updateTodoCalled = false
    var deleteTodoCalled = false

    var todosReceived: [TodoApp.TodoEntity] = []
    var errorMessage: String?

    func showTodos(_ todos: [TodoApp.TodoEntity]) {
        showTodosCalled = true
        todosReceived = todos
    }

    func showLoading() {
        showLoadingCalled = true
    }

    func hideLoading() {
        hideLoadingCalled = true
    }

    func showError(_ message: String) {
        showErrorCalled = true
        errorMessage = message
    }

    func updateTodo(at index: Int, with todo: TodoApp.TodoEntity) {
        updateTodoCalled = true
    }

    func deleteTodo(at index: Int) {
        deleteTodoCalled = true
    }
}

final class MockTodoListInteractor: TodoListInteractorProtocol {
    var presenter: (any TodoListInteractorOutputProtocol)?

    var loadTodosCalled = false
    var toggleCompletionCalled = false
    var deleteTodoCalled = false
    var searchTodosCalled = false

    func loadTodos() {
        loadTodosCalled = true
    }

    func toggleTodoCompletion(todo: TodoApp.TodoEntity) {
        toggleCompletionCalled = true
    }

    func deleteTodo(id: Int) {
        deleteTodoCalled = true
    }

    func searchTodos(query: String) {
        searchTodosCalled = true
    }
}

final class MockTodoListRouter: TodoListRouterProtocol {
    var navigateToDetailCalled = false
    var navigateToCreateCalled = false

    static func createModule() -> UIViewController {
        return UIViewController()
    }

    func navigateToTodoDetail(with todo: TodoApp.TodoEntity, delegate: any TodoDetailDelegate) {
        navigateToDetailCalled = true
    }

    func navigateToCreateTodo(delegate: any TodoDetailDelegate) {
        navigateToCreateCalled = true
    }
}

// MARK: - TodoListPresenterTests
final class TodoListPresenterTests: XCTestCase {
    var presenter: TodoListPresenter!
    var mockView: MockTodoListView!
    var mockInteractor: MockTodoListInteractor!
    var mockRouter: MockTodoListRouter!

    override func setUp() {
        super.setUp()
        mockView = MockTodoListView()
        mockInteractor = MockTodoListInteractor()
        mockRouter = MockTodoListRouter()
        presenter = TodoListPresenter(interactor: mockInteractor, router: mockRouter)

        presenter.view = mockView
        mockInteractor.presenter = presenter
    }

    override func tearDown() {
        presenter = nil
        mockView = nil
        mockInteractor = nil
        mockRouter = nil

        super.tearDown()
    }

    // MARK: - Tests
    func testViewDidLoad_CallsInteractorAndShowsLoading() {
        presenter.viewDidLoad()

        XCTAssertTrue(mockView.showLoadingCalled, "View should show loading")
        XCTAssertTrue(mockInteractor.loadTodosCalled, "Interactor should load todos")
    }

    func testDidLoadTodos_HidesLoadingAndShowsTodos() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        ]

        presenter.didLoadTodos(todos)

        XCTAssertTrue(mockView.hideLoadingCalled, "View should hide loading")
        XCTAssertTrue(mockView.showTodosCalled, "View should show todos")
        XCTAssertEqual(mockView.todosReceived.count, 1, "View should receive 1 todo")
    }

    func testDidFailToLoadTodos_ShowsError() {
        let error = TodoApp.AppError.networkError("Test Error")

        presenter.didFailToLoadTodos(with: error)

        XCTAssertTrue(mockView.hideLoadingCalled, "View should hide loading")
        XCTAssertTrue(mockView.showErrorCalled, "View should show error")
        XCTAssertNotNil(mockView.errorMessage, "Error message should not be nil")
    }

    func testDidSelectTodo_NavigatesToDetail() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        ]
        presenter.didLoadTodos(todos)

        presenter.didSelectTodo(at: 0)

        XCTAssertTrue(mockRouter.navigateToDetailCalled, "Router should navigate to detail")
    }

    func testDidTapCreateTodo_NavigatesToCreate() {
        presenter.didTapCreateTodo()

        XCTAssertTrue(mockRouter.navigateToCreateCalled, "Router should navigate to create")
    }

    func testDidToggleTodoCompletion_CallsInteractor() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        ]
        presenter.didLoadTodos(todos)

        presenter.didToggleTodoCompletion(at: 0)

        XCTAssertTrue(mockInteractor.toggleCompletionCalled, "Interactor should toggle completion")
    }

    func testDidDeleteTodo_CallsInteractor() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        ]
        presenter.didLoadTodos(todos)

        presenter.didDeleteTodoPresenter(at: 0)

        XCTAssertTrue(mockInteractor.deleteTodoCalled, "Interactor should delete todo")
    }

    func testDidSearchTodos_WithEmptyQuery_ShowsAllTodos() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        ]
        presenter.didLoadTodos(todos)
        mockView.showTodosCalled = false

        presenter.didSearchTodos(with: "")

        XCTAssertTrue(mockView.showTodosCalled, "View should show all todos")
        XCTAssertEqual(mockView.todosReceived.count, 1, "View should receive 1 todo")
    }

    func testDidSearchTodos_WithQuery_CallsInteractor() {
        presenter.didSearchTodos(with: "Test")

        XCTAssertTrue(mockInteractor.searchTodosCalled, "Interactor should search todos")
    }

    func testDidCancelSearch_ShowsAllTodos() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        ]
        presenter.didLoadTodos(todos)
        mockView.showTodosCalled = false

        presenter.didCancelSearch()

        XCTAssertTrue(mockView.showTodosCalled, "View should show all todos")
    }

    func testDidCreateTodo_AddsNewTodoToList() {
        let newTodo = TodoApp.TodoEntity(id: 2, todo: "New Task", completed: false, userId: 1)
        let existingTodos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        ]
        presenter.didLoadTodos(existingTodos)
        mockView.showTodosCalled = false

        presenter.didCreateTodo(newTodo)

        XCTAssertTrue(mockView.showTodosCalled, "View should show updated todos")
        XCTAssertEqual(mockView.todosReceived.count, 2, "View should receive 2 todos")
        XCTAssertEqual(mockView.todosReceived.first?.id, 2, "New todo should be first")
    }

    func testDidUpdateTodo_UpdatesTodoInList() {
        let originalTodo = TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        var updatedTodo = originalTodo
        updatedTodo.completed = true

        presenter.didLoadTodos([originalTodo])

        presenter.didUpdateTodo(updatedTodo, at: 0)

        XCTAssertTrue(mockView.updateTodoCalled, "View should update todo")
    }
}
