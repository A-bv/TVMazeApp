//
//  TestHostApp.swift
//  TVMazeAppUITestHost
//
//  Created by Alexandre Bevilacqua on 17.11.2026.
//

import SwiftUI
import SwiftData

@main
struct TestHostApp: App {
    @State private var searchViewModel = SearchViewModel(service: FakeTVMazeAPIService())

    init() {
        SearchHint.makeReadable()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView(searchViewModel: searchViewModel)
        }
        .modelContainer(for: SavedShowModel.self, inMemory: true)
    }
}
