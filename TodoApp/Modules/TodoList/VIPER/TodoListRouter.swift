//
//  TodoListRouter.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import UIKit

final class TodoListRouter {
    // MARK: - Properties
    weak var viewController: UIViewController?
}

// MARK: - TodoListRouterProtocol
extension TodoListRouter: TodoListRouterProtocol {
    static func createModule() -> UIViewController {
        let router = TodoListRouter()

        let interactor = TodoListInteractor(
            networkService: NetworkService(),
            persistenceService: CoreDataManager.shared,
            taskQueue: TaskQueueManager()
        )

        let presenter = TodoListPresenter(
            interactor: interactor,
            router: router
        )
        interactor.presenter = presenter

        let view = TodoListController(presenter: presenter)
        router.viewController = view
        presenter.view = view

        return UINavigationController(rootViewController: view)
    }

    func navigateToTodoDetail(with todo: TodoEntity, delegate: TodoDetailDelegate) {
        let detailVC = TodoDetailRouter.createModule(with: todo, delegate: delegate)
        viewController?.navigationController?.pushViewController(detailVC, animated: true)
    }

    func navigateToCreateTodo(delegate: TodoDetailDelegate) {
        let detailVC = TodoDetailRouter.createModule(with: nil, delegate: delegate)
        viewController?.navigationController?.pushViewController(detailVC, animated: true)
    }
}
