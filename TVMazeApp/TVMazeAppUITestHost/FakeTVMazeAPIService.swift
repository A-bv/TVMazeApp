//
//  FakeTVMazeAPIService.swift
//  TVMazeAppUITestHost
//
//  Created by Alexandre Bevilacqua on 17.11.2026.
//

import Foundation

final class FakeTVMazeAPIService: TVMazeAPIService {
    private enum Constants {
        static let noResultsSearch = "nothing"
        static let failingSearch = "fail"
        static let failingOnceSearch = "retry"
        static let newerSearch = "newer"
    }

    private var hasFailedOnce = false

    func fetchShows(name: String) async throws -> [ShowSearchModel] {
        switch name {
        case Constants.noResultsSearch:
            return []
        case Constants.failingSearch:
            throw TVMazeAPIServiceError.invalidResponse
        case Constants.failingOnceSearch where !hasFailedOnce:
            hasFailedOnce = true
            throw URLError(.notConnectedToInternet)
        case Constants.newerSearch:
            return [Self.newerShow]
        default:
            return Self.shows
        }
    }

    private static let shows = [
        makeShow(id: 1, name: "Northern Lights", premiered: "2019-03-02", ended: nil, status: "Running"),
        makeShow(id: 2, name: "Harbor Town", premiered: "2014-09-10", ended: "2018-05-20", status: "Ended"),
    ]

    private static let newerShow = makeShow(
        id: 1, name: "Northern Lights", premiered: "2019-03-02", ended: "2025-06-01", status: "Ended", updated: 1_767_312_000)

    private static func makeShow(id: Int, name: String, premiered: String, ended: String?, status: String, updated: Int = 1_767_225_600) -> ShowSearchModel {
        ShowSearchModel(show: Show(
            id: id,
            url: "https://www.tvmaze.com/shows/\(id)",
            name: name,
            type: "Scripted",
            language: "English",
            genres: ["Drama"],
            status: status,
            premiered: premiered,
            ended: ended,
            officialSite: nil,
            rating: Rating(average: 8.1),
            image: nil,
            summary: "<p>A sample show for UI tests.</p>",
            updated: updated))
    }
}
