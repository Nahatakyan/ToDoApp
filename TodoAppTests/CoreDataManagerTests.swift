//
//  CoreDataManagerTests.swift
//  TodoAppTests
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import CoreData
@testable import TodoApp
import XCTest

// MARK: - CoreDataManagerTests
final class CoreDataManagerTests: XCTestCase {
    var coreDataManager: CoreDataManager!

    override func setUp() {
        super.setUp()
        coreDataManager = CoreDataManager.shared
        clearAllData()
    }

    override func tearDown() {
        clearAllData()
        coreDataManager = nil

        super.tearDown()
    }

    // MARK: - Helper Methods
    private func clearAllData() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = TodoManagedObject.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)

        do {
            try coreDataManager.context.execute(deleteRequest)
            try coreDataManager.saveContext()
        } catch {
            print("Failed to clear data: \(error)")
        }
    }

    // MARK: - Tests
    func testSaveTodos_SavesSuccessfully() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task 1", completed: false, userId: 1),
            TodoApp.TodoEntity(id: 2, todo: "Test Task 2", completed: true, userId: 1)
        ]

        let expectation = XCTestExpectation(description: "Save todos")

        coreDataManager.saveTodos(todos) { result in
            switch result {
            case .success:
                XCTAssertTrue(true, "Todos saved successfully")
                expectation.fulfill()
            case .failure(let error):
                XCTFail("Failed to save todos: \(error)")
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }

    func testFetchTodos_FetchesSuccessfully() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Test Task", completed: false, userId: 1)
        ]

        let saveExpectation = XCTestExpectation(description: "Save todos")
        let fetchExpectation = XCTestExpectation(description: "Fetch todos")

        coreDataManager.saveTodos(todos) { _ in
            saveExpectation.fulfill()

            self.coreDataManager.fetchTodos { result in
                switch result {
                case .success(let fetchedTodos):
                    XCTAssertEqual(fetchedTodos.count, 1, "Should fetch 1 todo")
                    XCTAssertEqual(fetchedTodos.first?.id, 1, "Todo ID should match")
                    XCTAssertEqual(fetchedTodos.first?.todo, "Test Task", "Todo title should match")
                    fetchExpectation.fulfill()
                case .failure(let error):
                    XCTFail("Failed to fetch todos: \(error)")
                }
            }
        }

        wait(for: [saveExpectation, fetchExpectation], timeout: 5.0)
    }

    func testCreateTodo_CreatesSuccessfully() {
        let newTodo = TodoApp.TodoEntity(id: 1, todo: "New Task", completed: false, userId: 1)
        let expectation = XCTestExpectation(description: "Create todo")

        coreDataManager.createTodo(newTodo) { result in
            switch result {
            case .success(let todo):
                XCTAssertEqual(todo.id, 1, "Todo ID should match")
                XCTAssertEqual(todo.todo, "New Task", "Todo title should match")
                expectation.fulfill()
            case .failure(let error):
                XCTFail("Failed to create todo: \(error)")
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }

    func testUpdateTodo_UpdatesSuccessfully() {
        let originalTodo = TodoApp.TodoEntity(id: 1, todo: "Original Task", completed: false, userId: 1)
        var updatedTodo = originalTodo
        updatedTodo.todo = "Updated Task"
        updatedTodo.completed = true

        let createExpectation = XCTestExpectation(description: "Create todo")
        let updateExpectation = XCTestExpectation(description: "Update todo")

        coreDataManager.createTodo(originalTodo) { _ in
            createExpectation.fulfill()

            self.coreDataManager.updateTodo(updatedTodo) { result in
                switch result {
                case .success(let todo):
                    XCTAssertEqual(todo.todo, "Updated Task", "Todo title should be updated")
                    XCTAssertTrue(todo.completed, "Todo should be completed")
                    updateExpectation.fulfill()
                case .failure(let error):
                    XCTFail("Failed to update todo: \(error)")
                }
            }
        }

        wait(for: [createExpectation, updateExpectation], timeout: 5.0)
    }

    func testDeleteTodo_DeletesSuccessfully() {
        let todo = TodoApp.TodoEntity(id: 1, todo: "Task to Delete", completed: false, userId: 1)

        let createExpectation = XCTestExpectation(description: "Create todo")
        let deleteExpectation = XCTestExpectation(description: "Delete todo")
        let fetchExpectation = XCTestExpectation(description: "Fetch todos")

        coreDataManager.createTodo(todo) { _ in
            createExpectation.fulfill()

            self.coreDataManager.deleteTodo(id: 1) { result in
                deleteExpectation.fulfill()

                switch result {
                case .success:
                    self.coreDataManager.fetchTodos { fetchResult in
                        switch fetchResult {
                        case .success(let todos):
                            XCTAssertEqual(todos.count, 0, "Should have 0 todos after deletion")
                            fetchExpectation.fulfill()
                        case .failure(let error):
                            XCTFail("Failed to fetch todos: \(error)")
                        }
                    }
                case .failure(let error):
                    XCTFail("Failed to delete todo: \(error)")
                }
            }
        }

        wait(for: [createExpectation, deleteExpectation, fetchExpectation], timeout: 5.0)
    }

    func testSearchTodos_FindsMatchingTodos() {
        let todos = [
            TodoApp.TodoEntity(id: 1, todo: "Buy groceries", completed: false, userId: 1, todoDescription: "Milk and bread"),
            TodoApp.TodoEntity(id: 2, todo: "Clean house", completed: false, userId: 1, todoDescription: nil),
            TodoApp.TodoEntity(id: 3, todo: "Buy tickets", completed: false, userId: 1, todoDescription: "Concert tickets")
        ]

        let saveExpectation = XCTestExpectation(description: "Save todos")
        let searchExpectation = XCTestExpectation(description: "Search todos")

        coreDataManager.saveTodos(todos) { _ in
            saveExpectation.fulfill()

            self.coreDataManager.searchTodos(query: "buy") { result in
                switch result {
                case .success(let foundTodos):
                    XCTAssertEqual(foundTodos.count, 2, "Should find 2 todos with 'buy'")
                    searchExpectation.fulfill()
                case .failure(let error):
                    XCTFail("Failed to search todos: \(error)")
                }
            }
        }

        wait(for: [saveExpectation, searchExpectation], timeout: 5.0)
    }

    func testFirstLaunch_ReturnsCorrectValue() {
        UserDefaults.standard.removeObject(forKey: "hasLaunchedBefore")

        let isFirstLaunch = coreDataManager.isFirstLaunch

        XCTAssertTrue(isFirstLaunch, "Should be first launch")

        coreDataManager.setFirstLaunchCompleted()
        let isNotFirstLaunch = coreDataManager.isFirstLaunch

        XCTAssertFalse(isNotFirstLaunch, "Should not be first launch")
    }
}
