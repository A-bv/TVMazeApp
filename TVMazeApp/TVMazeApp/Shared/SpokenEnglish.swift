//
//  SpokenEnglish.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 25.12.2026.
//

import SwiftUI

extension Locale {
    static let english = Locale(identifier: "en")
}

extension LocalizedStringResource {
    var inEnglish: String {
        var resource = self
        resource.locale = .english
        return String(localized: resource)
    }
}

extension View {
    func spokenInEnglish(_ label: String) -> some View {
        accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .environment(\.locale, .english)
    }
}
