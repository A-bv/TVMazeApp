//
//  ShowItemModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 05.10.2026.
//

import Foundation

struct ShowItemModel: Identifiable, Equatable {
    private enum Constants {
        static let unknownYears = String(localized: "Upcoming")
        static let noRating = String(localized: "N/A")
        static let ratingTitle = String(localized: "Rating")
        static let spokenNoRating = String(localized: "Not available")
        static let noSummary = String(localized: "No summary available.")
    }

    let id: Int
    let name: String
    let posterURL: URL?
    let years: String?
    let status: String
    let genres: String
    let rating: String?
    let largePosterURL: URL?
    let summary: String?
    let type: String
    let language: String
    let websiteURL: URL?
    let lastUpdated: Date

    var yearsText: String { years ?? Constants.unknownYears }
    var ratingText: String { rating ?? Constants.noRating }
    var summaryText: String { summary ?? Constants.noSummary }

    var spokenRating: String { "\(Constants.ratingTitle) \(rating ?? Constants.spokenNoRating)" }

    var englishCard: String { spoken([name, englishYears, status, "Rating \(rating ?? "Not available")"]) }
    var englishRow: String { spoken([name, englishYears]) }
    var englishDetails: String { spoken([englishYears, status, type, language, genres]) }

    private var englishYears: String { years ?? "Upcoming" }

    private func spoken(_ parts: [String]) -> String {
        parts.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}
