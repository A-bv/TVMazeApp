//
//  FavoriteButton.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 07.10.2026.
//

import SwiftData
import SwiftUI

struct FavoriteButton: View {
    let show: ShowItemModel
    
    private enum Constants {
        static let buttonSize: CGFloat = 40
        static let backgroundOpacity: CGFloat = 0.3
        static let addIcon = "heart"
        static let removeIcon = "heart.fill"
        static let addTitle: LocalizedStringResource = "Add to favorites"
        static let removeTitle: LocalizedStringResource = "Remove from favorites"
    }

    @Environment(\.modelContext) private var context
    @Query private var favorites: [SavedShowModel]

    init(show: ShowItemModel) {
        self.show = show
        let id = show.id
        _favorites = Query(filter: #Predicate { $0.id == id })
    }

    var body: some View {
        let saved = favorites.first
        let title = saved == nil ? Constants.addTitle : Constants.removeTitle

        Button {
            if let saved {
                context.delete(saved)
            } else {
                context.insert(SavedShowModel(from: show))
            }
        } label: {
            Image(systemName: saved == nil ? Constants.addIcon : Constants.removeIcon)
                .font(.title2)
                .foregroundStyle(Color.primary)
                .frame(width: Constants.buttonSize, height: Constants.buttonSize)
                .background(.white.opacity(Constants.backgroundOpacity), in: Circle())
                .spokenInEnglish("\(title.inEnglish), \(show.name)")
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityInputLabels([Text(title)])
    }
}
