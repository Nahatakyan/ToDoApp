//
//  TodoCell.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import UIKit

final class TodoCell: UITableViewCell {
    // MARK: - Views
    @IBOutlet private var statusButton: UIButton!
    @IBOutlet private var titleLabel: UILabel!
    @IBOutlet private var descriptionLabel: UILabel!
    @IBOutlet private var dateLabel: UILabel!

    // MARK: - Properties
    static var height: CGFloat = UITableView.automaticDimension
    
    var onStatusButtonTapped: (() -> Void)?
}

// MARK: - Actions
private extension TodoCell {
    @IBAction func statusButtonAction(_ sender: UIButton) {
        onStatusButtonTapped?()
    }
}

// MARK: - Public methods
extension TodoCell {
    func setData(with todo: TodoEntity) {
        // Configure title with strikethrough if completed
        if todo.completed {
            titleLabel.attributedText = NSAttributedString(
                string: todo.todo,
                attributes: [
                    .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                    .foregroundColor: UIColor.gray
                ]
            )
        } else {
            titleLabel.attributedText = nil
            titleLabel.text = todo.todo
            titleLabel.textColor = .white
        }

        // Configure description
        if let description = todo.todoDescription, !description.isEmpty {
            descriptionLabel.text = description
            descriptionLabel.isHidden = false
        } else {
            descriptionLabel.isHidden = true
        }

        // Configure date
        dateLabel.text = todo.displayDate

        // Configure status button
        let imageName = todo.completed ? "checkmark.circle.fill" : "circle"
        statusButton.configuration?.image = UIImage(systemName: imageName)
        statusButton.tintColor = todo.completed ? .systemYellow : .gray
    }
}
