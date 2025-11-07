//
//  TodoDetailProtocols.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation
import UIKit

// MARK: - View Protocol
protocol TodoDetailViewProtocol: AnyObject {
    func displayTodo(_ todo: TodoEntity)
    func showLoading()
    func hideLoading()
    func showError(_ message: String)
    func dismiss()
}

// MARK: - Presenter Protocol
protocol TodoDetailPresenterProtocol: AnyObject {
    var view: TodoDetailViewProtocol? { get set }
//    var interactor: TodoDetailInteractorProtocol { get set }
//    var router: TodoDetailRouterProtocol { get set }

    var isEditMode: Bool { get }

    func viewDidLoad()
    func didTapSave(title: String, description: String)
    func didTapCancel()
}

// MARK: - Interactor Protocol
protocol TodoDetailInteractorProtocol: AnyObject {
    func createTodo(title: String, description: String)
    func updateTodo(_ todo: TodoEntity, title: String, description: String)
}

// MARK: - Interactor Output Protocol
protocol TodoDetailInteractorOutputProtocol: AnyObject {
    func didCreateTodo(_ todo: TodoEntity)
    func didUpdateTodo(_ todo: TodoEntity)
    func didFailWithError(_ error: Error)
}

// MARK: - Router Protocol
protocol TodoDetailRouterProtocol: AnyObject {
    static func createModule(with todo: TodoEntity?, delegate: TodoDetailDelegate) -> UIViewController

    func dismissView()
}
