//
//  FavoritesView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 07.10.2026.
//

import SwiftUI
import SwiftData

struct FavoritesView: View {
    private enum Constants {
        static let title = String(localized: "Favorites")
        static let emptyTitle = String(localized: "No favorites yet")
        static let emptyMessage = String(localized: "Tap the heart on a show to keep it here.")
        static let emptyIcon = "heart"
        static let deleteTitle = String(localized: "Delete")
        static let deleteIcon = "trash"
        static let thumbnailWidth: CGFloat = 50
        static let thumbnailHeight: CGFloat = 75
        static let thumbnailCornerRadius: CGFloat = 8
    }

    @Environment(\.modelContext) private var context
    @Query(sort: \SavedShowModel.savedAt, order: .reverse) private var favorites: [SavedShowModel]

    var body: some View {
        NavigationStack {
            List {
                ForEach(favorites) { favorite in
                    NavigationLink {
                        ShowDetailView(show: favorite.showItem)
                    } label: {
                        HStack {
                            PosterView(url: favorite.posterURL)
                                .frame(width: Constants.thumbnailWidth, height: Constants.thumbnailHeight)
                                .clipShape(.rect(cornerRadius: Constants.thumbnailCornerRadius))
                            VStack(alignment: .leading) {
                                Text(favorite.name).font(.headline)
                                if !favorite.showItem.yearsText.isEmpty {
                                    Text(favorite.showItem.yearsText)
                                }
                            }
                        }
                        .spokenInEnglish(favorite.showItem.englishRow)
                    }
                    .swipeActions {
                        Button(Constants.deleteTitle, systemImage: Constants.deleteIcon, role: .destructive) {
                            context.delete(favorite)
                        }
                        .labelStyle(.iconOnly)
                    }
                }
            }
            .overlay {
                if favorites.isEmpty {
                    ContentUnavailableView(
                        Constants.emptyTitle,
                        systemImage: Constants.emptyIcon,
                        description: Text(Constants.emptyMessage).foregroundStyle(.primary))
                }
            }
            .navigationTitle(Constants.title)
        }
    }
}
