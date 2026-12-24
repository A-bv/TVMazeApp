//
//  CardView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 06.10.2026.
//

import SwiftUI

struct CardView: View {
    private enum Constants {
        static let posterWidth: CGFloat = 210
        static let posterHeight: CGFloat = 295
        static let ratingIcon = "star.fill"
        static let ratingAccessibilityLabel = String(localized: "Rating")
        static let cornerRadius: CGFloat = 16
    }
    
    let show: ShowItemModel
    
    var body: some View {
        VStack(alignment: .leading) {
            PosterView(url: show.posterURL)
                .frame(width: Constants.posterWidth, height: Constants.posterHeight)
                .clipShape(.rect(cornerRadius: Constants.cornerRadius))
            
            Text(show.name)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(show.yearsText) • \(show.status)")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Label(show.ratingText, systemImage: Constants.ratingIcon)
                .glassEffect()
                .accessibilityLabel("\(Constants.ratingAccessibilityLabel) \(show.ratingText)")
        }
        .frame(width: Constants.posterWidth)
    }
}
