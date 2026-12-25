//
//  View+SpokenInEnglish.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 25.12.2026.
//

import SwiftUI

extension View {
    func spokenInEnglish(_ label: String) -> some View {
        accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .environment(\.locale, Locale(identifier: "en"))
    }
}
