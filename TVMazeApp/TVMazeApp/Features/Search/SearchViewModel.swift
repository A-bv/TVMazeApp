//
//  SearchViewModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 30.09.2026.
//

import Observation
import Foundation

@Observable
final class SearchViewModel {

    enum SearchState: Equatable {
        case idle
        case loading
        case loaded(shows: [ShowItemModel], entry: String)
        case failed(SearchFailure)
    }

    enum SearchFailure {
        case connection
        case service

        var message: String {
            switch self {
            case .connection: String(localized: "Check your internet connection.")
            case .service: String(localized: "TVmaze can't answer right now.")
            }
        }
    }

    static let startMessage = String(localized: "Type a show's name and press Search.")

    private let service: TVMazeAPIService
    private let transformer = ShowSearchTransformer()

    private(set) var state: SearchState = .idle

    init(service: TVMazeAPIService = TVMazeAPIServiceImpl()) {
        self.service = service
    }

    var announcement: String {
        switch state {
        case .idle: Self.startMessage
        case .loading: String(localized: "Loading")
        case .loaded(let shows, _): String(localized: "\(shows.count) results")
        case .failed(let failure): failure.message
        }
    }

    func loadShows(entry: String) async {
        let entry = entry.trimmingCharacters(in: .whitespaces)
        guard !entry.isEmpty else {
            state = .idle
            return
        }
        if case .loaded(_, entry) = state { return }
        state = .loading
        do {
            let results = try await service.fetchShows(name: entry)
            if Task.isCancelled { return }
            state = .loaded(shows: transformer.transform(results), entry: entry)
        } catch {
            if Task.isCancelled { return }
            state = .failed(error is URLError ? .connection : .service)
        }
    }
}
