//
//  SearchViewModelTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 30.09.2026.
//

import Testing
@testable import TVMazeApp
import Foundation

@MainActor
struct SearchViewModelTests {
    @Test func viewModel_whenSearchSucceeds_isLoadedWithShowsAndEntry() async {
        let fakeData = FakeShowSearchData.makeShows()
        let expected = ShowSearchTransformer().transform(fakeData)
        let sut = makeSut(service: MockTVMazeAPIService(mockedShows: fakeData))

        await sut.loadShows(entry: "girls")

        #expect(sut.state == .loaded(shows: expected, entry: "girls"))
    }

    @Test func viewModel_whenSearchFindsNothing_isLoadedWithNoShows() async {
        let sut = makeSut(service: MockTVMazeAPIService(mockedShows: []))

        await sut.loadShows(entry: "unknown show")

        #expect(sut.state == .loaded(shows: [], entry: "unknown show"))
    }

    @Test func viewModel_whenConnectionFails_isFailedWithConnection() async {
        let sut = makeSut(service: MockTVMazeAPIService(mockedShows: [], error: URLError(.notConnectedToInternet)))

        await sut.loadShows(entry: "girls")

        #expect(sut.state == .failed(.connection))
    }

    @Test func viewModel_whenServiceFails_isFailedWithService() async {
        let service = MockTVMazeAPIService(mockedShows: [], error: TVMazeAPIServiceError.invalidResponse)
        let sut = makeSut(service: service)

        await sut.loadShows(entry: "girls")

        #expect(sut.state == .failed(.service))
    }

    @Test func viewModel_whenSearchEnds_announcesTheResultsOrTheError() async {
        let sut = makeSut(service: MockTVMazeAPIService(mockedShows: FakeShowSearchData.makeShows()))
        await sut.loadShows(entry: "girls")
        #expect(sut.announcement == String(localized: "\(1) results"))

        let failingSut = makeSut(service: MockTVMazeAPIService(mockedShows: [], error: URLError(.notConnectedToInternet)))
        await failingSut.loadShows(entry: "girls")
        #expect(failingSut.announcement == String(localized: "Check your internet connection."))
    }

    @Test func viewModel_whenSearchIsLoading_announcesIt() async {
        let sut = makeSut(service: MockTVMazeAPIService(mockedShows: [], error: URLError(.cancelled)))

        await cancelledSearch(sut, entry: "girls")

        #expect(sut.announcement == String(localized: "Loading"))
    }

    @Test(arguments: ["", "   "])
    func viewModel_whenEntryIsBlank_goesBackToTheStartMessage(entry: String) async {
        let service = MockTVMazeAPIService(mockedShows: FakeShowSearchData.makeShows())
        let sut = makeSut(service: service)

        await sut.loadShows(entry: "girls")
        await sut.loadShows(entry: entry)

        #expect(service.fetchCallCount == 1)
        #expect(sut.state == .idle)
        #expect(sut.announcement == String(localized: "Type a show's name and press Search."))
    }

    @Test func viewModel_whenEntryHasSpacesAround_searchesWithoutThem() async {
        let sut = makeSut(service: MockTVMazeAPIService(mockedShows: []))

        await sut.loadShows(entry: " girls ")

        #expect(sut.state == .loaded(shows: [], entry: "girls"))
    }

    @Test func viewModel_whenEntryIsAlreadyLoaded_doesNotSearchAgain() async {
        let service = MockTVMazeAPIService(mockedShows: [])
        let sut = makeSut(service: service)

        await sut.loadShows(entry: "girls")
        await sut.loadShows(entry: "girls")

        #expect(service.fetchCallCount == 1)
    }

    @Test func viewModel_whenEntryChanges_searchesAgain() async {
        let service = MockTVMazeAPIService(mockedShows: [])
        let sut = makeSut(service: service)

        await sut.loadShows(entry: "girls")
        await sut.loadShows(entry: "lost")

        #expect(service.fetchCallCount == 2)
        #expect(sut.state == .loaded(shows: [], entry: "lost"))
    }

    @Test func viewModel_whenLastSearchFailed_searchesAgain() async {
        let service = MockTVMazeAPIService(mockedShows: [], error: TVMazeAPIServiceError.invalidResponse)
        let sut = makeSut(service: service)

        await sut.loadShows(entry: "girls")
        await sut.loadShows(entry: "girls")

        #expect(service.fetchCallCount == 2)
    }

    @Test func viewModel_whenCancelledSearchFails_staysLoading() async {
        let service = MockTVMazeAPIService(mockedShows: [], error: URLError(.cancelled))
        let sut = makeSut(service: service)

        await cancelledSearch(sut, entry: "girls")

        #expect(sut.state == .loading)
    }

    @Test func viewModel_whenCancelledSearchSucceeds_staysLoading() async {
        let service = MockTVMazeAPIService(mockedShows: FakeShowSearchData.makeShows())
        let sut = makeSut(service: service)

        await cancelledSearch(sut, entry: "girls")

        #expect(sut.state == .loading)
    }
}

extension SearchViewModelTests {
    private func makeSut(service: TVMazeAPIService) -> SearchViewModel {
        SearchViewModel(service: service)
    }

    private func cancelledSearch(_ sut: SearchViewModel, entry: String) async {
        let search = Task { await sut.loadShows(entry: entry) }
        search.cancel()
        await search.value
    }
}

private final class MockTVMazeAPIService: TVMazeAPIService {
    private let mockedShows: [ShowSearchModel]
    private let error: Error?
    private(set) var fetchCallCount = 0
    
    init(
        mockedShows: [ShowSearchModel],
        error: Error? = nil
    ) {
        self.mockedShows = mockedShows
        self.error = error
    }
    
    func fetchShows(name: String) async throws -> [ShowSearchModel] {
        fetchCallCount += 1
        guard let error else {
            return mockedShows
        }
        
        throw error
    }
}
