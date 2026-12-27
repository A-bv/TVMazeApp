//
//  ShowSearchTransformer.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 05.10.2026.
//

import Foundation

struct ShowSearchTransformer {
    private enum Constants {
        static let htmlEntities = [
            (code: "&quot;", character: "\""),
            (code: "&apos;", character: "'"),
            (code: "&lt;", character: "<"),
            (code: "&gt;", character: ">"),
            (code: "&nbsp;", character: " "),
            (code: "&amp;", character: "&"),
        ]
    }
    
    func transform(_ models: [ShowSearchModel]) -> [ShowItemModel] {
        models.map { model in
            let show = model.show

            return ShowItemModel(
                id: show.id,
                name: show.name,
                posterURL: makeURL(string: show.image?.medium),
                years: buildTimeRange(start: show.premiered, end: show.ended),
                status: show.status,
                genres: show.genres.joined(separator: ", "),
                rating: formatRating(rating: show.rating.average),
                largePosterURL: makeURL(string: show.image?.original),
                summary: cleanSummary(htmlSummary: show.summary),
                type: show.type,
                language: show.language ?? "",
                websiteURL: makeURL(string: show.officialSite) ?? makeURL(string: show.url),
                lastUpdated: Date(timeIntervalSince1970: TimeInterval(show.updated)))
        }
    }
    
    private func buildTimeRange(start: String?, end: String?) -> String? {
        guard let startYear = start?.split(separator: "-").first else {
            return nil
        }
        guard let endYear = end?.split(separator: "-").first, endYear != startYear else {
            return String(startYear)
        }
        return "\(startYear) – \(endYear)"
    }
    
    private func makeURL(string: String?) -> URL? {
        guard let string else { return nil }
        return URL(string: string)
    }
    
    private func formatRating(rating: Double?) -> String? {
        guard let rating else { return nil }
        return String(format: "%.1f", rating)
    }
    
    private func cleanSummary(htmlSummary: String?) -> String? {
        guard let htmlSummary else { return nil }
        let text = htmlSummary
            .replacingOccurrences(of: "</p>\\s*<p[^>]*>", with: "\n\n", options: .regularExpression)
            .replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        let summary = decodeEntities(text).trimmingCharacters(in: .whitespacesAndNewlines)
        return summary.isEmpty ? nil : summary
    }

    private func decodeEntities(_ text: String) -> String {
        let decodedNumbers = text.replacing(#/&#(\d+);/#) { match in
            UInt32(match.1).flatMap(Unicode.Scalar.init).map { String(Character($0)) } ?? String(match.0)
        }
        return Constants.htmlEntities.reduce(decodedNumbers) { result, entity in
            result.replacingOccurrences(of: entity.code, with: entity.character)
        }
    }
}
