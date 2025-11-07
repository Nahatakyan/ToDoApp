//
//  CoreDataManager.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import CoreData
import Foundation

final class CoreDataManager {
    // MARK: - Properties
    static let shared = CoreDataManager()

    private let containerName = "TodoDataModel"
    private let firstLaunchKey = "hasLaunchedBefore"

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: containerName)
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return container
    }()

    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }

    // MARK: - Initialization
    private init() {
        // Make singltone
    }
}

// MARK: - DataPersistenceProtocol
extension CoreDataManager: DataPersistenceProtocol {
    var isFirstLaunch: Bool {
        return !UserDefaults.standard.bool(forKey: firstLaunchKey)
    }

    func setFirstLaunchCompleted() {
        UserDefaults.standard.set(true, forKey: firstLaunchKey)
    }

    func saveTodos(_ todos: [TodoEntity], completion: @escaping (Result<Void, Error>) -> Void) {
        performBackgroundTask { context in
            do {
                let fetchRequest: NSFetchRequest<NSFetchRequestResult> = TodoManagedObject.fetchRequest()
                let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
                try context.execute(deleteRequest)

                for todo in todos {
                    let managedObject = TodoManagedObject(context: context)
                    managedObject.id = Int64(todo.id)
                    managedObject.todo = todo.todo
                    managedObject.completed = todo.completed
                    managedObject.userId = Int64(todo.userId)
                    managedObject.todoDescription = todo.todoDescription
                    managedObject.createdDate = todo.createdDate
                }

                try context.save()

                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(AppError.persistenceError(error.localizedDescription)))
                }
            }
        }
    }

    func fetchTodos(completion: @escaping (Result<[TodoEntity], Error>) -> Void) {
        performBackgroundTask { context in
            do {
                let fetchRequest: NSFetchRequest<TodoManagedObject> = TodoManagedObject.fetchRequest()
                fetchRequest.sortDescriptors = [NSSortDescriptor(key: "createdDate", ascending: false)]

                let managedObjects = try context.fetch(fetchRequest)
                let todos = managedObjects.compactMap { self.convertToEntity($0) }

                DispatchQueue.main.async {
                    completion(.success(todos))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(AppError.persistenceError(error.localizedDescription)))
                }
            }
        }
    }

    func createTodo(_ todo: TodoEntity, completion: @escaping (Result<TodoEntity, Error>) -> Void) {
        performBackgroundTask { context in
            do {
                let managedObject = TodoManagedObject(context: context)
                managedObject.id = Int64(todo.id)
                managedObject.todo = todo.todo
                managedObject.completed = todo.completed
                managedObject.userId = Int64(todo.userId)
                managedObject.todoDescription = todo.todoDescription
                managedObject.createdDate = todo.createdDate

                try context.save()

                if let entity = self.convertToEntity(managedObject) {
                    DispatchQueue.main.async {
                        completion(.success(entity))
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(AppError.persistenceError("Не удалось создать объект")))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(AppError.persistenceError(error.localizedDescription)))
                }
            }
        }
    }

    func updateTodo(_ todo: TodoEntity, completion: @escaping (Result<TodoEntity, Error>) -> Void) {
        performBackgroundTask { context in
            do {
                let fetchRequest: NSFetchRequest<TodoManagedObject> = TodoManagedObject.fetchRequest()
                fetchRequest.predicate = NSPredicate(format: "id == %d", todo.id)

                let results = try context.fetch(fetchRequest)

                guard
                    let managedObject = results.first
                else {
                    DispatchQueue.main.async {
                        completion(.failure(AppError.notFound))
                    }
                    return
                }

                managedObject.todo = todo.todo
                managedObject.completed = todo.completed
                managedObject.todoDescription = todo.todoDescription

                try context.save()

                if let entity = self.convertToEntity(managedObject) {
                    DispatchQueue.main.async {
                        completion(.success(entity))
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(AppError.persistenceError("Не удалось обновить объект")))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(AppError.persistenceError(error.localizedDescription)))
                }
            }
        }
    }

    func deleteTodo(id: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        performBackgroundTask { context in
            do {
                let fetchRequest: NSFetchRequest<TodoManagedObject> = TodoManagedObject.fetchRequest()
                fetchRequest.predicate = NSPredicate(format: "id == %d", id)

                let results = try context.fetch(fetchRequest)

                guard
                    let managedObject = results.first
                else {
                    DispatchQueue.main.async {
                        completion(.failure(AppError.notFound))
                    }
                    return
                }

                context.delete(managedObject)
                try context.save()

                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(AppError.persistenceError(error.localizedDescription)))
                }
            }
        }
    }

    func searchTodos(query: String, completion: @escaping (Result<[TodoEntity], Error>) -> Void) {
        performBackgroundTask { context in
            do {
                let fetchRequest: NSFetchRequest<TodoManagedObject> = TodoManagedObject.fetchRequest()
                fetchRequest.predicate = NSPredicate(format: "todo CONTAINS[cd] %@ OR todoDescription CONTAINS[cd] %@", query, query)
                fetchRequest.sortDescriptors = [NSSortDescriptor(key: "createdDate", ascending: false)]

                let managedObjects = try context.fetch(fetchRequest)
                let todos = managedObjects.compactMap { self.convertToEntity($0) }

                DispatchQueue.main.async {
                    completion(.success(todos))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(AppError.persistenceError(error.localizedDescription)))
                }
            }
        }
    }
}

// MARK: - Actions
private extension CoreDataManager {
    func convertToEntity(_ managedObject: TodoManagedObject) -> TodoEntity? {
        guard
            let todo = managedObject.todo,
            let createdDate = managedObject.createdDate
        else {
            return nil
        }

        return TodoEntity(
            id: Int(managedObject.id),
            todo: todo,
            completed: managedObject.completed,
            userId: Int(managedObject.userId),
            todoDescription: managedObject.todoDescription,
            createdDate: createdDate
        )
    }

    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        persistentContainer.performBackgroundTask(block)
    }
}

// MARK: - Public methods
extension CoreDataManager {
    func saveContext() throws {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            try context.save()
        }
    }
}
