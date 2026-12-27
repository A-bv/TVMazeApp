//
//  ShowItemModelTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 25.12.2026.
//

import Foundation
import Testing
@testable import TVMazeApp

@MainActor
struct ShowItemModelTests {
    @Test func show_whenSpoken_readsItInOneGoInEnglish() throws {
        let show = try #require(ShowSearchTransformer().transform(FakeShowSearchData.makeShows()).first)
        #expect(show.englishCard == "valid name, 2021 – 2022, status, Rating 5.4")
        #expect(show.englishRow == "valid name, 2021 – 2022")
        #expect(show.englishDetails == "2021 – 2022, status, type, language, genres")
    }

    @Test func show_whenItHasARating_showsItInTheRegionsFormat() throws {
        let show = try #require(ShowSearchTransformer().transform(FakeShowSearchData.makeShows()).first)
        #expect(show.ratingText == 5.4.formatted(.number.precision(.fractionLength(1))))
        #expect(show.englishCard.hasSuffix("Rating 5.4"))
    }

    @Test func show_whenDataIsMissing_saysItWithoutEmptyParts() throws {
        let shows = FakeShowSearchData.makeShows(withNilValues: true, isUpcoming: true)
        let show = try #require(ShowSearchTransformer().transform(shows).first)
        #expect(show.spokenRating == "\(String(localized: "Rating")) \(String(localized: "Not available"))")
        #expect(show.englishDetails == "Upcoming, In Development, type, genres")
        #expect(show.statusText == "\(String(localized: "Upcoming")) • In Development")
    }

    @Test func show_whenItRunsWithoutAPremiereDate_isNotUpcoming() throws {
        let url = try #require(Bundle(for: MockedURLSession.self).url(forResource: "girls_search_response", withExtension: "json"))
        let recordedShows = try JSONDecoder().decode([ShowSearchModel].self, from: Data(contentsOf: url))
        let show = try #require(ShowSearchTransformer().transform(recordedShows).last)

        #expect(show.years == nil)
        #expect(show.statusText == "Running")
        #expect(!show.englishCard.contains("Upcoming"))
    }
}
