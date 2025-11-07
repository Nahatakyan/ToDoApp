//
//  TodoListController.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import UIKit

final class TodoListController: UIViewController {
    // MARK: - Views
    @IBOutlet private var tableView: UITableView!
    @IBOutlet private var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private var emptyStateLabel: UILabel!

    private lazy var searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.searchResultsUpdater = self
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchBar.placeholder = "Search"
        controller.searchBar.delegate = self
        return controller
    }()

    // MARK: - Properties
    let presenter: TodoListPresenterProtocol

    private var todos: [TodoEntity] = []

    // MARK: - Initialization
    init(presenter: TodoListPresenterProtocol) {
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
}

// MARK: - Setup UI
private extension TodoListController {
    func setupUI() {
        setupNavigation()

        title = "Задачи"
        tableView.register(UINib(nibName: TodoCell.name, bundle: nil), forCellReuseIdentifier: TodoCell.name)
    }

    func setupNavigation() {
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.largeTitleTextAttributes = [
            .foregroundColor: UIColor.whiteText
        ]
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.whiteText
        ]
        navigationController?.navigationBar.barTintColor = .backgroundBlack
        navigationController?.navigationBar.tintColor = .yellowTint

        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false

        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "square.and.pencil"),
            style: .plain,
            target: self,
            action: #selector(didTapCreate)
        )
        addButton.tintColor = .yellowTint
        navigationItem.rightBarButtonItem = addButton
    }
}

// MARK: - Actions
private extension TodoListController {
    @objc func didTapCreate() {
        presenter.didTapCreateTodo()
    }
}

// MARK: - TodoListViewProtocol
extension TodoListController: TodoListViewProtocol {
    func showTodos(_ todos: [TodoEntity]) {
        self.todos = todos
        emptyStateLabel.isHidden = !todos.isEmpty
        tableView.reloadData()
    }

    func showLoading() {
        loadingIndicator.startAnimating()
        tableView.isHidden = true
    }

    func hideLoading() {
        loadingIndicator.stopAnimating()
        tableView.isHidden = false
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

    func updateTodo(at index: Int, with todo: TodoEntity) {
        todos[index] = todo
        tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
    }

    func deleteTodo(at index: Int) {
        todos.remove(at: index)
        tableView.deleteRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
        emptyStateLabel.isHidden = !todos.isEmpty
    }
}

// MARK: - UITableViewDataSource
extension TodoListController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todos.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: TodoCell.name, for: indexPath) as! TodoCell
        let todo = todos[indexPath.row]
        cell.setData(with: todo)
        cell.onStatusButtonTapped = { [weak self] in
            self?.presenter.didToggleTodoCompletion(at: indexPath.row)
        }
        return cell
    }
}

// MARK: - UITableViewDelegate
extension TodoListController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter.didSelectTodo(at: indexPath.row)
    }

    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in

            let editAction = UIAction(
                title: "Редактировать",
                image: UIImage(systemName: "pencil")
            ) { [weak self] _ in
                self?.presenter.didSelectTodo(at: indexPath.row)
            }

            let shareAction = UIAction(
                title: "Поделиться",
                image: UIImage(systemName: "square.and.arrow.up")
            ) { [weak self] _ in
                guard let self else { return }
                let todo = self.todos[indexPath.row]
                let activityVC = UIActivityViewController(
                    activityItems: [todo.todo],
                    applicationActivities: nil
                )
                self.present(activityVC, animated: true)
            }

            let deleteAction = UIAction(
                title: "Удалить",
                image: UIImage(systemName: "trash"),
                attributes: .destructive
            ) { [weak self] _ in
                self?.presenter.didDeleteTodoPresenter(at: indexPath.row)
            }

            return UIMenu(title: "", children: [editAction, shareAction, deleteAction])
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return TodoCell.height
    }
}

// MARK: - UISearchResultsUpdating
extension TodoListController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text else { return }
        presenter.didSearchTodos(with: query)
    }
}

// MARK: - UISearchBarDelegate
extension TodoListController: UISearchBarDelegate {
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        presenter.didCancelSearch()
    }
}
