//
//  TodoDetailPresenter.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

// MARK: - TodoDetailPresenter
final class TodoDetailPresenter {
    // MARK: - Properties
    weak var view: TodoDetailViewProtocol?
    private var interactor: TodoDetailInteractorProtocol
    private var router: TodoDetailRouterProtocol

    private var todo: TodoEntity?
    private weak var delegate: TodoDetailDelegate?

    var isEditMode: Bool {
        return todo != nil
    }

    // MARK: - Initialization
    init(
        todo: TodoEntity?,
        delegate: TodoDetailDelegate,
        interactor: TodoDetailInteractorProtocol,
        router: TodoDetailRouterProtocol
    ) {
        self.todo = todo
        self.delegate = delegate
        self.interactor = interactor
        self.router = router
    }
}

// MARK: - TodoDetailPresenterProtocol
extension TodoDetailPresenter: TodoDetailPresenterProtocol {
    func viewDidLoad() {
        if let todo = todo {
            view?.displayTodo(todo)
        }
    }

    func didTapSave(title: String, description: String) {
        guard
            !title.trimmingCharacters(in: .whitespaces).isEmpty
        else {
            view?.showError("Название задачи не может быть пустым")
            return
        }

        view?.showLoading()

        if let existingTodo = todo {
            interactor.updateTodo(existingTodo, title: title, description: description)
        } else {
            interactor.createTodo(title: title, description: description)
        }
    }

    func didTapCancel() {
        router.dismissView()
    }
}

// MARK: - TodoDetailInteractorOutputProtocol
extension TodoDetailPresenter: TodoDetailInteractorOutputProtocol {
    func didCreateTodo(_ todo: TodoEntity) {
        view?.hideLoading()
        delegate?.didCreateTodo(todo)
        router.dismissView()
    }

    func didUpdateTodo(_ todo: TodoEntity) {
        view?.hideLoading()
        delegate?.didUpdateTodo(todo)
        router.dismissView()
    }

    func didFailWithError(_ error: Error) {
        view?.hideLoading()
        view?.showError(error.localizedDescription)
    }
}
