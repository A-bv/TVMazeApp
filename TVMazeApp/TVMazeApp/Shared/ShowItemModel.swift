//
//  ShowItemModel.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 05.10.2026.
//

import Foundation

struct ShowItemModel: Identifiable, Equatable {
    private enum Constants {
        static let unknownYears: LocalizedStringResource = "Upcoming"
        static let noRating = String(localized: "N/A")
        static let ratingTitle: LocalizedStringResource = "Rating"
        static let spokenNoRating: LocalizedStringResource = "Not available"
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

    var yearsText: String { years ?? String(localized: Constants.unknownYears) }
    var ratingText: String { localRating ?? Constants.noRating }
    var summaryText: String { summary ?? Constants.noSummary }

    var spokenRating: String { "\(String(localized: Constants.ratingTitle)) \(localRating ?? String(localized: Constants.spokenNoRating))" }

    var englishCard: String { spoken([name, englishYears, status, englishRating]) }
    var englishRow: String { spoken([name, englishYears]) }
    var englishDetails: String { spoken([englishYears, status, type, language, genres]) }

    private var localRating: String? {
        rating.flatMap(Double.init)?.formatted(.number.precision(.fractionLength(1)))
    }
    private var englishYears: String { years ?? Constants.unknownYears.inEnglish }
    private var englishRating: String {
        "\(Constants.ratingTitle.inEnglish) \(rating ?? Constants.spokenNoRating.inEnglish)"
    }

    private func spoken(_ parts: [String]) -> String {
        parts.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}
