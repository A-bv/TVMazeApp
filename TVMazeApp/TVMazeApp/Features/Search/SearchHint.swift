//
//  SearchHint.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 28.12.2026.
//

import UIKit

enum SearchHint {
    static let text = String(localized: "Search a show")
    private static let opacity = 0.6

    static func makeReadable() {
        UISearchTextField.appearance().attributedPlaceholder = NSAttributedString(
            string: text,
            attributes: [.foregroundColor: UIColor.label.withAlphaComponent(opacity)])
    }
}
