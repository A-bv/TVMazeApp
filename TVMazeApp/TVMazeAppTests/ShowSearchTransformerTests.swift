//
//  ShowSearchTransformerTests.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 05.10.2026.
//

import Testing
@testable import TVMazeApp
import Foundation

@MainActor
struct ShowSearchTransformerTests {
    @Test func transformer_withInitialData_transformsToExpectedData() {
        let sut = makeSut()
        let shows = FakeShowSearchData.makeShows()
        let transformedShows = sut.transform(shows)
        
        #expect(transformedShows.count == 1)
        #expect(transformedShows.first?.name == "valid name")
        #expect(transformedShows.first?.years == "2021 – 2022")
        #expect(transformedShows.first?.rating == "5.4")
        #expect(transformedShows.first?.summary == "Text test.")
        #expect(transformedShows.first?.websiteURL == URL(string: "https://www.site.com"))
        #expect(transformedShows.first?.lastUpdated == Date(timeIntervalSince1970: 1790843609))
    }
    
    @Test func transformer_withNilData_transformsToExpectedData() {
        let sut = makeSut()
        let shows = FakeShowSearchData.makeShows(withNilValues: true)
        let transformedShows = sut.transform(shows)
        
        #expect(transformedShows.first?.years == "2021")
        #expect(transformedShows.first?.rating == String(localized: "N/A"))
        #expect(transformedShows.first?.summary == String(localized: "No summary available."))
        #expect(transformedShows.first?.websiteURL == URL(string: "www.maze-url.com"))
    }

    @Test(arguments: [
        ("<p>Tom &amp; Jerry&#39;s &quot;chase&quot;</p>", "Tom & Jerry's \"chase\""),
        ("<p>First part.</p><p>Second part.</p>", "First part.\n\nSecond part."),
        ("<p>One line.<br>Next line.</p>", "One line.\nNext line."),
        ("<p></p>", String(localized: "No summary available.")),
    ])
    func transformer_withHTMLSummary_returnsPlainText(html: String, expected: String) {
        let sut = makeSut()
        let shows = FakeShowSearchData.makeShows(summary: html)
        let transformedShows = sut.transform(shows)

        #expect(transformedShows.first?.summary == expected)
    }

    @Test func transformer_withUpcomingShow_usesDefaults() {
        let sut = makeSut()
        let shows = FakeShowSearchData.makeShows(isUpcoming: true)
        let transformedShows = sut.transform(shows)

        #expect(transformedShows.first?.years == String(localized: "Upcoming"))
        #expect(transformedShows.first?.posterURL == nil)
        #expect(transformedShows.first?.largePosterURL == nil)
        #expect(transformedShows.first?.language == "")
    }
}

extension ShowSearchTransformerTests {
    private func makeSut() -> ShowSearchTransformer {
        ShowSearchTransformer()
    }
}
