//
//  TVMazeAppUITests.swift
//  TVMazeAppUITests
//
//  Created by Alexandre Bevilacqua on 05.11.2026.
//

import XCTest

final class TVMazeAppUITests: XCTestCase {
    private enum Constants {
        static let search = "show"
        static let noResultsSearch = "nothing"
        static let blankSearch = "   "
        static let failingSearch = "fail"
        static let failingOnceSearch = "retry"
        static let newerSearch = "newer"
        static let showName = "Northern Lights"
        static let secondShowName = "Harbor Town"
        static let addLabel = "Add to favorites, Northern Lights"
        static let secondAddLabel = "Add to favorites, Harbor Town"
        static let removeLabel = "Remove from favorites, Northern Lights"
        static let favoritesTab = "Favorites"
        static let noFavoritesTitle = "No favorites yet"
        static let deleteLabel = "Delete"
        static let welcomeTitle = "Search for a show"
        static let noResultsTitle = "No Results for “nothing”"
        static let errorTitle = "Something went wrong"
        static let creditTitle = "Data from TVmaze (CC BY-SA)"
        static let connectionErrorMessage = "Check your internet connection."
        static let retryTitle = "Try again"
        static let updatedFavorite = "Northern Lights, 2019 – 2025"
        static let showCard = "Northern Lights, 2019, Running, Rating 8.1"
        static let showDetails = "2019, Running, Scripted, English, Drama"
        static let showSummary = "A sample show for UI tests."
        static let websiteTitle = "Website"
        static let frenchTitle = "Séries TV"
        static let frenchRating = "Note 8,1"
        static let frenchFavoritesTab = "Favoris"
        static let systemSearchClearButton = "_UITextFieldClearButton"
        static let timeout: TimeInterval = 10
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSearchFavoriteAndDeleteFlow() {
        let app = launchedApp()
        search(Constants.search, in: app)
        let addButton = app.buttons[Constants.addLabel].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()
        XCTAssertTrue(app.buttons[Constants.removeLabel].firstMatch.waitForExistence(timeout: Constants.timeout))

        openTab(Constants.favoritesTab, in: app)
        let favorite = app.cells.firstMatch
        XCTAssertTrue(favorite.waitForExistence(timeout: Constants.timeout))
        favorite.swipeLeft()
        app.buttons[Constants.deleteLabel].firstMatch.tap()
        XCTAssertTrue(favorite.waitForNonExistence(timeout: Constants.timeout))
        XCTAssertTrue(app.staticTexts[Constants.noFavoritesTitle].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testHeartAddsThenRemovesAFavorite() {
        let app = launchedApp()
        search(Constants.search, in: app)
        let addButton = app.buttons[Constants.addLabel].firstMatch
        let removeButton = app.buttons[Constants.removeLabel].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()
        XCTAssertTrue(removeButton.waitForExistence(timeout: Constants.timeout))
        removeButton.tap()
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))

        openTab(Constants.favoritesTab, in: app)
        XCTAssertTrue(app.staticTexts[Constants.noFavoritesTitle].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testFavoriteIsUpdatedByANewerSearch() {
        let app = launchedApp()
        search(Constants.search, in: app)
        let addButton = app.buttons[Constants.addLabel].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()
        XCTAssertTrue(app.buttons[Constants.removeLabel].firstMatch.waitForExistence(timeout: Constants.timeout))

        app.searchFields.buttons.firstMatch.tap()
        search(Constants.newerSearch, in: app)
        XCTAssertTrue(app.buttons[Constants.secondAddLabel].waitForNonExistence(timeout: Constants.timeout))

        openTab(Constants.favoritesTab, in: app)
        let favorite = app.descendants(matching: .any)[Constants.updatedFavorite].firstMatch
        XCTAssertTrue(favorite.waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testFavoritesShowTheLastAddedFirst() {
        let app = launchedApp()
        search(Constants.search, in: app)
        let addButton = app.buttons[Constants.addLabel].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()
        XCTAssertTrue(app.buttons[Constants.removeLabel].firstMatch.waitForExistence(timeout: Constants.timeout))
        app.buttons[Constants.secondAddLabel].tap()

        openTab(Constants.favoritesTab, in: app)

        XCTAssertTrue(app.cells.element(boundBy: 1).waitForExistence(timeout: Constants.timeout))
        let lastAdded = app.cells.firstMatch.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", Constants.secondShowName))
        XCTAssertTrue(lastAdded.firstMatch.exists)
    }

    @MainActor
    func testResultsStayAfterComingBackFromAShow() {
        let app = launchedApp()
        search(Constants.search, in: app)
        let card = app.buttons[Constants.showCard]
        XCTAssertTrue(card.waitForExistence(timeout: Constants.timeout))
        card.tap()
        XCTAssertTrue(app.navigationBars[Constants.showName].waitForExistence(timeout: Constants.timeout))

        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(card.waitForExistence(timeout: Constants.timeout))
        XCTAssertFalse(app.activityIndicators.firstMatch.exists)
    }

    @MainActor
    func testShowDetailCreditsTVmaze() {
        let app = launchedApp()
        search(Constants.search, in: app)
        let card = app.buttons[Constants.showCard]
        XCTAssertTrue(card.waitForExistence(timeout: Constants.timeout))
        card.tap()

        XCTAssertTrue(app.descendants(matching: .any)[Constants.creditTitle].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testShowDetailShowsTheShow() {
        let app = launchedApp()
        search(Constants.search, in: app)
        let card = app.buttons[Constants.showCard]
        XCTAssertTrue(card.waitForExistence(timeout: Constants.timeout))
        card.tap()

        XCTAssertTrue(app.staticTexts[Constants.showDetails].waitForExistence(timeout: Constants.timeout))
        XCTAssertTrue(app.staticTexts[Constants.showSummary].exists)
        XCTAssertTrue(app.descendants(matching: .any)[Constants.websiteTitle].exists)
    }

    @MainActor
    func testAppIsTranslatedInFrench() {
        let app = launchedApp(language: "fr", locale: "fr_FR")
        XCTAssertTrue(app.navigationBars[Constants.frenchTitle].waitForExistence(timeout: Constants.timeout))
        search(Constants.search, in: app)
        XCTAssertTrue(app.buttons[Constants.addLabel].firstMatch.waitForExistence(timeout: Constants.timeout))
        XCTAssertTrue(app.tabBars.buttons[Constants.frenchFavoritesTab].exists)
        app.buttons[Constants.showCard].tap()
        XCTAssertTrue(app.descendants(matching: .any)[Constants.frenchRating].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testWholeCardCanBeReachedInLandscape() {
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = launchedApp()
        search(Constants.search, in: app)
        let card = app.buttons[Constants.showCard]
        XCTAssertTrue(card.waitForExistence(timeout: Constants.timeout))

        app.scrollViews.firstMatch.swipeUp()

        XCTAssertLessThanOrEqual(card.frame.maxY, app.tabBars.firstMatch.frame.minY)
    }

    @MainActor
    func testSearchWithNoResultsShowsNoResults() {
        let app = launchedApp()
        search(Constants.noResultsSearch, in: app)
        XCTAssertTrue(app.staticTexts[Constants.noResultsTitle].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testBlankSearchGoesBackToTheStartMessage() {
        let app = launchedApp()
        search(Constants.search, in: app)
        XCTAssertTrue(app.buttons[Constants.showCard].waitForExistence(timeout: Constants.timeout))

        app.searchFields.buttons.firstMatch.tap()
        search(Constants.blankSearch, in: app)

        XCTAssertTrue(app.staticTexts[Constants.welcomeTitle].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testFailingSearchShowsTheError() {
        let app = launchedApp()
        search(Constants.failingSearch, in: app)
        XCTAssertTrue(app.staticTexts[Constants.errorTitle].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testFailedSearchWorksWhenSubmittedAgain() {
        let app = launchedApp()
        search(Constants.failingOnceSearch, in: app)
        XCTAssertTrue(app.staticTexts[Constants.errorTitle].waitForExistence(timeout: Constants.timeout))

        app.searchFields.firstMatch.tap()
        app.searchFields.firstMatch.typeText("\n")

        XCTAssertTrue(app.buttons[Constants.showCard].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testConnectionFailureCanBeRetried() {
        let app = launchedApp()
        search(Constants.failingOnceSearch, in: app)
        XCTAssertTrue(app.staticTexts[Constants.connectionErrorMessage].waitForExistence(timeout: Constants.timeout))

        app.buttons[Constants.retryTitle].tap()

        XCTAssertTrue(app.buttons[Constants.showCard].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testWelcomeHasNoAccessibilityIssues() throws {
        let app = launchedApp()
        XCTAssertTrue(app.staticTexts[Constants.welcomeTitle].waitForExistence(timeout: Constants.timeout))
        try audit(app, for: .all.subtracting([.dynamicType, .textClipped]))
    }

    @MainActor
    func testNoResultsHaveNoAccessibilityIssues() throws {
        let app = launchedApp()
        search(Constants.noResultsSearch, in: app)
        XCTAssertTrue(app.staticTexts[Constants.noResultsTitle].waitForExistence(timeout: Constants.timeout))
        try audit(app)
    }

    @MainActor
    func testErrorHasNoAccessibilityIssues() throws {
        let app = launchedApp()
        search(Constants.failingSearch, in: app)
        XCTAssertTrue(app.staticTexts[Constants.errorTitle].waitForExistence(timeout: Constants.timeout))
        try audit(app)
    }

    @MainActor
    func testNoFavoritesHaveNoAccessibilityIssues() throws {
        let app = launchedApp()
        openTab(Constants.favoritesTab, in: app)
        XCTAssertTrue(app.staticTexts[Constants.noFavoritesTitle].waitForExistence(timeout: Constants.timeout))
        try audit(app)
    }

    @MainActor
    func testSearchResultsHaveNoAccessibilityIssues() throws {
        let app = launchedApp()
        search(Constants.search, in: app)
        XCTAssertTrue(app.buttons[Constants.addLabel].firstMatch.waitForExistence(timeout: Constants.timeout))
        try audit(app)
    }

    @MainActor
    func testShowDetailHasNoAccessibilityIssues() throws {
        let app = launchedApp()
        search(Constants.search, in: app)
        let card = app.buttons[Constants.showCard]
        XCTAssertTrue(card.waitForExistence(timeout: Constants.timeout))
        card.tap()
        XCTAssertTrue(app.navigationBars[Constants.showName].waitForExistence(timeout: Constants.timeout))
        app.swipeUp()
        try audit(app, for: .all.subtracting(.contrast))
    }

    @MainActor
    func testFavoritesHaveNoAccessibilityIssues() throws {
        let app = launchedApp()
        search(Constants.search, in: app)
        let addButton = app.buttons[Constants.addLabel].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()
        openTab(Constants.favoritesTab, in: app)
        XCTAssertTrue(app.cells.firstMatch.waitForExistence(timeout: Constants.timeout))
        try audit(app)
    }

    @MainActor
    private func audit(_ app: XCUIApplication, for types: XCUIAccessibilityAuditType = .all) throws {
        try app.performAccessibilityAudit(for: types) { issue in
            issue.detailedDescription.contains(Constants.systemSearchClearButton)
        }
    }

    @MainActor
    private func launchedApp(language: String = "en", locale: String = "en_US") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(\(language))", "-AppleLocale", locale]
        app.launch()
        return app
    }

    @MainActor
    private func search(_ text: String, in app: XCUIApplication) {
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: Constants.timeout))
        field.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: Constants.timeout))
        field.typeText(text + "\n")
    }

    @MainActor
    private func openTab(_ name: String, in app: XCUIApplication) {
        let tab = app.tabBars.buttons[name]
        XCTAssertTrue(tab.waitForExistence(timeout: Constants.timeout))
        tab.tap()
    }
}
