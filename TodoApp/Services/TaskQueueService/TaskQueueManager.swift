//
//  TaskQueueManager.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

final class TaskQueueManager {
    // MARK: - Properties
    private let queue: DispatchQueue

    // MARK: - Initialization
    init(qos: DispatchQoS = .userInitiated, label: String = "com.todoapp.taskqueue") {
        self.queue = DispatchQueue(label: label, qos: qos, attributes: .concurrent)
    }

    // MARK: - Private Methods
    private func executeTask(_ task: @escaping () -> Void, completion: (() -> Void)? = nil) {
        queue.async {
            task()

            DispatchQueue.main.async {
                completion?()
            }
        }
    }
}

// MARK: - TaskQueueProtocol
extension TaskQueueManager: TaskQueueProtocol {
    func execute(_ task: @escaping () -> Void, completion: (() -> Void)?) {
        executeTask(task, completion: completion)
    }

    func executeAsync(_ task: @escaping () -> Void) {
        executeTask(task, completion: nil)
    }
}
