//
//  TodoDetailController.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import UIKit

final class TodoDetailController: UIViewController {
    // MARK: - Views
    @IBOutlet private var titleTextField: UITextField!
    @IBOutlet private var dateLabel: UILabel!
    @IBOutlet private var descriptionTextView: UITextView!
    @IBOutlet private var descriptionPlaceholderLabel: UILabel!

    private lazy var loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()

    // MARK: - Properties
    private let presenter: TodoDetailPresenterProtocol

    // MARK: - Initialization
    init(presenter: TodoDetailPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: Self.name, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter.viewDidLoad()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        titleTextField.becomeFirstResponder()
    }
}

// MARK: - SetupUI
private extension TodoDetailController {
    func setupUI() {
        setupNavigation()

        dateLabel.text = Date().string()
        NSLayoutConstraint.activate([
            descriptionTextView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -8)
        ])
    }

    func setupNavigation() {
        navigationController?.navigationBar.barTintColor = .backgroundBlack
        navigationController?.navigationBar.tintColor = .yellowTint
    }
}

// MARK: - Actions
private extension TodoDetailController {
    @objc func didTapSave() {
        let title = titleTextField.text ?? ""
        let description = descriptionTextView.text ?? ""
        presenter.didTapSave(title: title, description: description)
    }

    @objc func didTapCancel() {
        presenter.didTapCancel()
    }

    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
}

// MARK: - TodoDetailViewProtocol
extension TodoDetailController: TodoDetailViewProtocol {
    func displayTodo(_ todo: TodoEntity) {
        titleTextField.text = todo.todo
        descriptionTextView.text = todo.todoDescription
        descriptionPlaceholderLabel.isHidden = !(todo.todoDescription?.isEmpty ?? true)

        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yy"
        dateLabel.text = formatter.string(from: todo.createdDate)
    }

    func showLoading() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: loadingIndicator)
        loadingIndicator.startAnimating()
        view.isUserInteractionEnabled = false
    }

    func hideLoading() {
        loadingIndicator.stopAnimating()

        let saveButton = UIBarButtonItem(
            title: "Готово",
            style: .done,
            target: self,
            action: #selector(didTapSave)
        )
        navigationItem.rightBarButtonItem = saveButton
        view.isUserInteractionEnabled = true
    }

    func showError(_ message: String) {
        let alert = UIAlertController(
            title: "Ошибка",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(
            UIAlertAction(
                title: "OK",
                style: .default
            )
        )
        present(alert, animated: true)
    }

    func dismiss() {
        dismiss(animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension TodoDetailController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        descriptionTextView.becomeFirstResponder()
        return true
    }
}

// MARK: - UITextViewDelegate
extension TodoDetailController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        descriptionPlaceholderLabel.isHidden = !textView.text.isEmpty
    }
}
