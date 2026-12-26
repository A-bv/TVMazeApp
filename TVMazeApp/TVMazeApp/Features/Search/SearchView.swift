//
//  SearchView.swift
//  TVMazeApp
//
//  Created by Alexandre Bevilacqua on 26.09.2026.
//

import SwiftData
import SwiftUI

struct SearchView: View {
    private enum Constants {
        static let title = String(localized: "TV Shows")
        static let searchPrompt = String(localized: "Search a show")
        static let errorTitle = String(localized: "Something went wrong")
        static let errorIcon = "exclamationmark.triangle"
        static let retryTitle = String(localized: "Try again")
        static let emptyTitle = String(localized: "Search for a show")
        static let emptyMessage = String(localized: "Type a show's name and press Search.")
        static let emptyIcon = "tv"
    }
    
    let viewModel: SearchViewModel

    @State private var searchText = ""
    @State private var submittedSearch = ""
    @State private var submitCount = 0

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(Constants.title)
                .searchable(
                    text: $searchText,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: Constants.searchPrompt)
                .onSubmit(of: .search) {
                    submittedSearch = searchText
                    submitCount += 1
                }
                .onChange(of: viewModel.state) {
                    if let announcement = viewModel.announcement {
                        AccessibilityNotification.Announcement(announcement).post()
                    }
                }
                .task(id: submitCount) {
                    await viewModel.loadShows(entry: submittedSearch)
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            ContentUnavailableView(
                Constants.emptyTitle,
                systemImage: Constants.emptyIcon,
                description: Text(Constants.emptyMessage).foregroundStyle(.primary))
        case .failed(let failure):
            ContentUnavailableView {
                Label(Constants.errorTitle, systemImage: Constants.errorIcon)
            } description: {
                Text(failure.message).foregroundStyle(.primary)
            } actions: {
                Button(Constants.retryTitle) {
                    submitCount += 1
                }
                .buttonStyle(.glass)
            }
            .accessibilityElement(children: .contain)
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let shows, let entry) where shows.isEmpty:
            ContentUnavailableView.search(text: entry)
                .accessibilityElement(children: .contain)
        case .loaded(let shows, _):
            ScrollView {
                ScrollView(.horizontal) {
                    HStack(alignment: .top) {
                        ForEach(shows) { show in
                            NavigationLink {
                                ShowDetailView(show: show)
                            } label: {
                                CardView(show: show)
                            }
                            .buttonStyle(.plain)
                            .accessibilityInputLabels([show.name])
                            .overlay(alignment: .topTrailing) {
                                FavoriteButton(show: show)
                                    .glassEffect(.regular.interactive(), in: .circle)
                                    .padding()
                            }
                        }
                    }
                    .padding()
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .accessibilityElement(children: .contain)
        }
    }
}

#Preview {
    SearchView(viewModel: SearchViewModel())
        .modelContainer(for: SavedShowModel.self, inMemory: true)
}
