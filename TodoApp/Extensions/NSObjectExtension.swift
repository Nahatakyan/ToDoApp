//
//  NSObjectExtension.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

extension NSObject {
    @objc class var name: String {
        return String(describing: self)
    }
}
