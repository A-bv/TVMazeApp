//
//  FakeShowSearchData.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 05.10.2026.
//

@testable import TVMazeApp

enum FakeShowSearchData {
    static func makeShows(withNilValues: Bool = false, isUpcoming: Bool = false, ended: String = "2022-09-17", officialSite: String = "https://www.site.com", summary: String = "<p>Text <b>test.</b></p>") -> [ShowSearchModel] {
        let show = Show(
                id: 0,
                url: "www.maze-url.com",
                name: "valid name",
                type: "type",
                language: isUpcoming ? nil : "language",
                genres: ["genres"],
                status: isUpcoming ? "In Development" : "status",
                premiered: isUpcoming ? nil : "2021-09-17",
                ended: withNilValues ? nil : ended,
                officialSite: withNilValues ? nil : officialSite,
                rating: Rating(average: withNilValues ? nil : 5.4),
                image: isUpcoming ? nil : ShowImage(medium: "medium", original: "original"),
                summary: withNilValues ? nil : summary,
                updated: 1790843609)
            
            return [ShowSearchModel(show: show)]
    }
}
