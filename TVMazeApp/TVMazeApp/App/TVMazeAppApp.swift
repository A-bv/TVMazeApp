//
//  TVMazeAppApp.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 26.09.2026.
//

import SwiftUI
import SwiftData

@main
struct TVMazeAppApp: App {
    @State private var searchViewModel = SearchViewModel()

    init() {
        SearchHint.makeReadable()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView(searchViewModel: searchViewModel)
        }
        .modelContainer(for: SavedShowModel.self)
    }
}
