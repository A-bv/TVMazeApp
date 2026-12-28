//
//  ShowDetailView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 07.10.2026.
//

import SwiftUI

struct ShowDetailView: View {
    private enum Constants {
        static let ratingIcon = "star.fill"
        static let websiteTitle = String(localized: "Website")
        static let updatedTitle = String(localized: "Last updated:")
        static let creditTitle = String(localized: "Data from TVmaze (CC BY-SA)")
        static let creditURL = URL(string: "https://www.tvmaze.com")
        static let cornerRadius: CGFloat = 16
        static let posterAspectRatio: CGFloat = 2 / 3
        static let wideScreenPosterHeight: CGFloat = 480
    }

    let show: ShowItemModel

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                PosterView(url: show.largePosterURL)
                    .aspectRatio(Constants.posterAspectRatio, contentMode: .fit)
                    .clipShape(.rect(cornerRadius: Constants.cornerRadius))
                    .frame(maxWidth: .infinity, maxHeight: horizontalSizeClass == .regular ? Constants.wideScreenPosterHeight : nil)

                VStack(alignment: .leading) {
                    titleLayout {
                        Text(show.name)
                            .font(.title.bold())
                            .spokenInEnglish(show.name)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        HStack {
                            Label(show.ratingText, systemImage: Constants.ratingIcon)
                                .glassEffect()
                                .accessibilityLabel(show.spokenRating)
                            FavoriteButton(show: show)
                                .glassEffect()
                        }
                    }

                    VStack(alignment: .leading) {
                        Text(show.statusText)
                        Text([show.type, show.language].filter { !$0.isEmpty }.joined(separator: " • "))
                        Text(show.genres)
                    }
                    .spokenInEnglish(show.englishDetails)
                    .accessibilityAddTraits(.isStaticText)
                }
                .accessibilityElement(children: .contain)

                Spacer()
                Text(show.summaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .focusable()
                    .environment(\.locale, show.summary == nil ? .current : .english)
                    .accessibilityElement(children: .contain)

                VStack(alignment: .leading) {
                    if let url = show.websiteURL {
                        Link(Constants.websiteTitle, destination: url)
                            .buttonStyle(.glass)
                    }

                    Text("\(Constants.updatedTitle) \(show.lastUpdated.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)

                    if let url = Constants.creditURL {
                        Link(Constants.creditTitle, destination: url)
                    }
                }
                .accessibilityElement(children: .contain)
            }
            .padding()
        }
        .navigationTitle(show.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var titleLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
    }
}

#Preview {
    ShowDetailView(
        show: ShowItemModel(
            id: 169,
            name: "Breaking Bad",
            posterURL: URL(string: "https://static.tvmaze.com/uploads/images/medium_portrait/501/1253519.jpg"),
            years: "2008 – 2019",
            status: "Ended",
            genres: "Drama, Crime, Thriller",
            rating: "9.2",
            largePosterURL: URL(string: "https://static.tvmaze.com/uploads/images/original_untouched/501/1253519.jpg"),
            summary: "Breaking Bad follows protagonist Walter White, a chemistry teacher who lives in New Mexico with his wife and teenage son who has cerebral palsy. White is diagnosed with Stage III cancer and given a prognosis of two years left to live. With a new sense of fearlessness based on his medical prognosis, and a desire to secure his family's financial security, White chooses to enter a dangerous world of drugs and crime and ascends to power in this world.",
            type: "Scripted",
            language: "English",
            websiteURL: URL(string: "http://www.amc.com/shows/breaking-bad"),
            lastUpdated: Date(timeIntervalSince1970: 1769198028)))
}
