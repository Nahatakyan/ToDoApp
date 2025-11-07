//
//  TodoDetailRouter.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import UIKit

// MARK: - TodoDetailRouter
final class TodoDetailRouter {
    // MARK: - Properties
    weak var viewController: UIViewController?
}

// MARK: - TodoDetailRouterProtocol
extension TodoDetailRouter: TodoDetailRouterProtocol {
    static func createModule(with todo: TodoEntity?, delegate: TodoDetailDelegate) -> UIViewController {
        let router = TodoDetailRouter()

        let interactor = TodoDetailInteractor(
            persistenceService: CoreDataManager.shared,
            taskQueue: TaskQueueManager()
        )

        let presenter = TodoDetailPresenter(
            todo: todo,
            delegate: delegate,
            interactor: interactor,
            router: router
        )
        interactor.presenter = presenter

        let view = TodoDetailController(presenter: presenter)
        presenter.view = view
        router.viewController = view

        return view
    }

    func dismissView() {
        viewController?.dismiss(animated: true)
    }
}
