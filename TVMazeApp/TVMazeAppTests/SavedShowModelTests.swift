//
//  SavedShowModelTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 03.11.2026.
//

import Foundation
import SwiftData
import Testing
@testable import TVMazeApp

@MainActor
struct SavedShowModelTests {
    @Test func savedShow_whenConvertedBack_matchesTheOriginalShow() throws {
        let show = try #require(ShowSearchTransformer().transform(FakeShowSearchData.makeShows()).first)
        let savedShow = SavedShowModel(from: show)
        #expect(savedShow.showItem == show)
    }

    @Test func savedShow_whenSaved_comesBackWithItsData() throws {
        let show = try makeShow()
        let container = try makeContainer()
        let context = container.mainContext

        context.insert(SavedShowModel(from: show))
        try context.save()

        let savedShows = try context.fetch(FetchDescriptor<SavedShowModel>())
        #expect(savedShows.map(\.showItem) == [show])
    }

    @Test func savedShow_whenSavedTwice_isNotDuplicated() throws {
        let show = try makeShow()
        let container = try makeContainer()
        let context = container.mainContext

        context.insert(SavedShowModel(from: show))
        try context.save()
        context.insert(SavedShowModel(from: show))
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<SavedShowModel>()) == 1)
    }

    @Test func favorite_whenToggled_isSavedThenRemoved() throws {
        let show = try makeShow()
        let container = try makeContainer()
        let context = container.mainContext

        context.toggleFavorite(show, saved: nil)
        try context.save()
        let saved = try #require(context.fetch(FetchDescriptor<SavedShowModel>()).first)
        #expect(saved.showItem == show)

        context.toggleFavorite(show, saved: saved)
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<SavedShowModel>()) == 0)
    }

    @Test func savedShow_withMissingData_savesNoPlaceholder() throws {
        let shows = FakeShowSearchData.makeShows(withNilValues: true, isUpcoming: true)
        let show = try #require(ShowSearchTransformer().transform(shows).first)
        let savedShow = SavedShowModel(from: show)

        #expect(savedShow.years == nil)
        #expect(savedShow.rating == nil)
        #expect(savedShow.summary == nil)
        #expect(savedShow.showItem.yearsText == String(localized: "Upcoming"))
        #expect(savedShow.showItem.ratingText == String(localized: "N/A"))
        #expect(savedShow.showItem.summaryText == String(localized: "No summary available."))
    }

    @Test(arguments: [("8.1", 8.1), ("10.0", 10), ("N/A", nil), ("", nil), (nil, nil)] as [(String?, Double?)])
    func savedShow_withARatingSavedAsTextByAnOlderVersion_readsItAsANumber(savedRating: String?, rating: Double?) throws {
        let savedShow = SavedShowModel(from: try makeShow())
        savedShow.rating = savedRating
        #expect(savedShow.showItem.rating == rating)
    }

    @Test func savedShow_whenSaved_keepsItsRatingWithADotInEveryRegion() throws {
        #expect(SavedShowModel(from: try makeShow()).rating == "5.4")
    }

    @Test func savedShow_whenANewerVersionArrives_isUpdatedAndKeepsItsPlace() throws {
        let savedShow = SavedShowModel(from: try makeShow())
        let savedAt = savedShow.savedAt
        let newerShow = makeVersion(of: savedShow.showItem, updatedAfter: 60)

        savedShow.update(from: newerShow)

        #expect(savedShow.showItem == newerShow)
        #expect(savedShow.savedAt == savedAt)
    }

    @Test func savedShow_whenAnOlderVersionArrives_staysTheSame() throws {
        let show = try makeShow()
        let savedShow = SavedShowModel(from: show)

        savedShow.update(from: makeVersion(of: show, updatedAfter: -60))

        #expect(savedShow.showItem == show)
    }
}

extension SavedShowModelTests {
    private func makeShow() throws -> ShowItemModel {
        try #require(ShowSearchTransformer().transform(FakeShowSearchData.makeShows()).first)
    }

    private func makeVersion(of show: ShowItemModel, updatedAfter seconds: TimeInterval) -> ShowItemModel {
        ShowItemModel(
            id: show.id,
            name: "New name",
            posterURL: URL(string: "https://example.com/poster.jpg"),
            years: "2012 – 2030",
            status: "New status",
            genres: "New genre",
            rating: 1.0,
            largePosterURL: URL(string: "https://example.com/large.jpg"),
            summary: "New summary",
            type: "New type",
            language: "New language",
            websiteURL: URL(string: "https://example.com"),
            lastUpdated: show.lastUpdated.addingTimeInterval(seconds))
    }

    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(for: SavedShowModel.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }
}
