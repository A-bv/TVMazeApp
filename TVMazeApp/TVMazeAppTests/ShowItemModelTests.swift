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
    @Test func show_whenSpoken_readsItsCardAndDetailsInOneGo() throws {
        let show = try #require(ShowSearchTransformer().transform(FakeShowSearchData.makeShows()).first)
        #expect(show.spokenCard == "valid name, 2021 – 2022, status, \(String(localized: "Rating")) 5.4")
        #expect(show.spokenDetails == "2021 – 2022, status, type, language, genres")
    }

    @Test func show_whenDataIsMissing_saysItWithoutEmptyParts() throws {
        let shows = FakeShowSearchData.makeShows(withNilValues: true, isUpcoming: true)
        let show = try #require(ShowSearchTransformer().transform(shows).first)
        #expect(show.spokenRating == "\(String(localized: "Rating")) \(String(localized: "Not available"))")
        #expect(show.spokenDetails == "\(String(localized: "Upcoming")), status, type, genres")
    }
}
