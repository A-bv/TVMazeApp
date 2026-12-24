# TVMazeApp

**Search TV shows, read their details, and keep favorites on device.**

![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 26.5+](https://img.shields.io/badge/iOS-26.5%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

TVMazeApp is a SwiftUI app that shows the fundamentals of an iOS app (networking, local storage, tests, accessibility and localization), built with the most recent techniques at the time of writing (iOS 26, late 2026). It is deliberately kept minimal, without extra features or third-party dependencies, so each part is quick to understand. See [TVMaze-plus](https://github.com/A-bv/TVMaze-plus) for the full-featured version.

<p align="center">
  <img src="docs/screenshots/search.png" width="190" alt="Search results for “stranger” shown as a horizontal carousel of poster cards">
  <img src="docs/screenshots/detail.png" width="190" alt="Stranger Things detail screen with poster, rating, favorite button, genres and summary">
  <img src="docs/screenshots/favorites.png" width="190" alt="Favorites tab listing two saved shows, each with its poster thumbnail, name and years">
  <img src="docs/screenshots/detail-dark.png" width="190" alt="The detail screen in dark mode">
</p>

## Features

- Search shows from the [TVmaze API](https://www.tvmaze.com/api) by name and browse the results as poster cards.
- Open a show for its full details and a link to its website.
- Save favorites on device from any card or detail screen, and find them in their own tab, newest first.
- Use the app in English or French. Show details, such as the summary, stay in English, as TVmaze sends them.

## Interface

- **Liquid Glass (iOS 26):** Apple's new see-through design. `glassEffect` gives any view the glass look, and the `.glassProminent` button style makes a button stand out with it.
- **Tabs (iOS 18):** each tab is declared with the new `Tab` API, instead of the older `.tabItem`.
- **Search:** `.searchable` adds the standard iOS search bar, and the ViewModel loads the results when the user presses Search on the keyboard.
- **Empty states (iOS 17):** `ContentUnavailableView` shows a message before the first search, when a search fails, with a button to try again, or when there are no favorites, and Apple's standard "No Results" view when nothing is found.
- **Accessibility:** VoiceOver labels describe what buttons do and what values mean, and text adapts to the user's chosen size.
- **Localization (Xcode 15):** a String Catalog holds the app's text in English and French, instead of the older `.strings` files.

## Architecture

The app follows MVVM (Model, View, ViewModel). The code has five layers:

- **Entry** starts the app: the App.
- **Presentation** is what the user sees and taps: the Screens.
  - e.g. a list of shows, a search bar.
- **Logic** is the work behind a screen: its ViewModel, and the Transformer that shapes data. A ViewModel has no UI code, so tests run it directly. A screen without logic has no ViewModel.
  - e.g. the search has one, to load results and handle an error. The detail screen has none.
- **Persistence** saves data on the device: the Local store. A screen that saves and reads data uses it directly, with no ViewModel, because SwiftData handles that (the MV pattern, Model-View).
  - e.g. the favorites.
- **Networking** talks to the server: the Service fetches data, and the Session sends its requests. The Web API is the **Server**, outside the app.

In MVVM terms, a Screen is the View, and the Models are the plain data that the layers pass to each other.

- e.g. a show with its name, poster and rating. It has three Models: a networking model as the Web API sends it, a domain model as the Screens show it, and a persistence model as the Local store saves it.

<p align="center">
  <a href="docs/architecture-dark.png">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.png">
      <img src="docs/architecture-light.png" width="100%" alt="Architecture diagram: when the app starts, the App starts the Screens and creates the ViewModel and the Local store. Screens read and save in the Local store and send actions to their ViewModel. The ViewModel maps data with the Transformer and asks the Service for data, which sends requests through the Session to the Web API over HTTPS.">
    </picture>
  </a>
  <br>
  <sub>Full size: <a href="docs/architecture-light.png">light</a> · <a href="docs/architecture-dark.png">dark</a></sub>
</p>

<details>
<summary><b>Built with</b></summary>

| Role | Kind | Name |
| --- | --- | --- |
| Web API | `EXTERNAL` | the [TVmaze API](https://www.tvmaze.com/api), at `api.tvmaze.com`, and its pictures, at `static.tvmaze.com` |

The app uses no third-party library.

</details>
<details>
<summary><b>Architecture alternatives</b></summary>

Why not another architecture:

- **MVC** puts the logic in view controllers. SwiftUI has none, and logic in views cannot be tested without the UI.
- **TCA** (The Composable Architecture) sends every change through one store and its reducers. Here each screen's state stays local, so a shared store is not needed.
- **VIPER** splits each screen into five parts. Here the screens are small, so most parts would be nearly empty.
- **Clean Architecture** adds use-case layers between the screens and the data. Here there is one API and one local store, so these layers would only pass calls through.

</details>

### Workflow

1. **Launch.** The *App* creates the search *ViewModel* and the *Local store*, and opens the first *Screen*.
2. **Action.** When you search, the screen asks its *ViewModel* to load the results.
   - e.g. `SearchViewModel.loadShows`.
3. **Data.** The ViewModel asks the *Service*, which sends the request through the *Session* to the *Web API*. The *Transformer* shapes the answer for the screen.
   - e.g. `ShowSearchTransformer`.
4. **Saving.** When you tap the heart, the screen saves or removes the show in the Local store.
   - e.g. `FavoriteButton`.
5. **Next screen.** Tapping a card opens the show's detail screen.
   - e.g. a `NavigationLink` in the search results.

### Presentation

- **Screen updates:** when data changes, SwiftUI redraws only the parts that show it. The ViewModel is created once with `@State`, instead of the older `@StateObject`, and passed to the screen that uses it.
- **Navigation:** screens open the next one themselves. Tapping a card follows a `NavigationLink` to the detail screen, inside a `NavigationStack`. UIKit apps often needed a separate coordinator object to move between screens.
- **Liquid Glass (iOS 26):** Apple's new see-through design. `glassEffect` gives any view the glass look, and the `.glassProminent` button style makes a button stand out with it.
- **Search:** `.searchable` adds the standard iOS search bar, and the ViewModel loads the results when the user presses Search on the keyboard.
- **Empty states (iOS 17):** `ContentUnavailableView` shows a message before the first search or when a search fails, and Apple's standard "No Results" view when nothing is found.
- **Accessibility:** VoiceOver labels describe what buttons do and what values mean, and text adapts to the user's chosen size.
- **Localization (Xcode 15):** a String Catalog holds the app's text in English and French, instead of the older `.strings` files.
- **Tabs (iOS 18):** each tab is declared with the new `Tab` API, instead of the older `.tabItem`.

### Logic

- **Observation (iOS 17):** marking the ViewModel `@Observable` lets the view observe its changes, with no extra code. It replaces the older `ObservableObject`, and the view still updates when it receives the ViewModel as a plain property.
- **Concurrency (Xcode 26):** with the new `MainActor` default isolation, all code runs on the main thread, the one that updates the screen, unless marked otherwise. So the ViewModel needs no `@MainActor`, and the app passes Swift 6's strict concurrency checks.
- **Loading and errors:** the ViewModel tracks loading and errors, so the screen shows a spinner while waiting and an error message when something fails.
- **Transformer:** the API sends raw data, such as dates like "2016-07-15" and summaries with HTML tags. The Transformer turns it into the domain models the screens use: years like "2016 – 2025", a rating like "8.4" and the summary as plain text. When the dates, the rating or the summary are missing, it leaves them empty, and the domain model shows a text such as "N/A" in their place, in the app's language. When the API changes, the screens don't have to.
- **Dependency injection:** the ViewModel receives its service through a protocol, so unit tests can give it a fake service. The screen receives its ViewModel from outside, so UI tests can run the app with a fake service too.

### Networking

- **`async/await`:** the app waits for the API's answer without freezing the screen, instead of using the older completion handlers.
- **`Decodable`:** turns the API's JSON text into networking models automatically. Fields the API sometimes leaves out are optional, so a missing one doesn't cause an error. Only the fields the app uses are decoded, so changes to the others can't break a search.
- **Typed errors:** a bad status and bad JSON each have their own error case, so tests check each one. A network failure stays a `URLError`.
- **DataSession:** a protocol that exists only for tests. In the app the service uses `URLSession`, but for tests we give it a fake session instead. Both follow `DataSession`, so the service accepts either one and is tested without internet.

### Persistence

- **SwiftData (iOS 17):** Apple's tool for saving data on the device, newer than Core Data. Marking a class `@Model` is enough for SwiftData to save it, here the favorites.
- **Reads:** `@Query`, the SwiftData version of Core Data's `@FetchRequest`, loads the favorites into a view and refreshes it by itself whenever one is added or removed.
- **Writes:** views save and delete favorites through the model context, SwiftData's object for changes, which they reach with `@Environment`. For example, the favorite button turns the show on screen into a saved favorite.

## Build & run

Requires Xcode 26.5 or later.

```sh
git clone https://github.com/A-bv/TVMazeApp.git
cd TVMazeApp
open TVMazeApp/TVMazeApp.xcodeproj
```

Press **⌘R** to run the app and **⌘U** to run the tests, or from the terminal:

```sh
xcodebuild test -project TVMazeApp/TVMazeApp.xcodeproj -scheme TVMazeApp \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Replace `iPhone 17 Pro` with any iPhone simulator on iOS 26.5 or later listed by `xcrun simctl list devices available`.

## Tests

- **Swift Testing:** Apple's testing framework, newer than XCTest. `@Test` marks a test, `#expect` checks a result or an error, and `#require` stops a test early when something it needs is missing.
- **Coverage:** the service, the ViewModel and the Transformer are tested with mocks, and the saved favorites with an in-memory database, all without internet.
- **UI tests:** `XCUIAutomation` drives a test version of the app through search, favorites, show details, empty results, errors, retried searches and French, and `performAccessibilityAudit` checks the search, detail and favorites screens. Contrast is not checked on the detail screen, where iOS 26 fades text under the tab bar. The test version injects a fake service, so the tests need no network and the app has no test code. They're written in XCTest because Swift Testing doesn't support UI tests.
- **Real API data:** a JSON file recorded from the real API, with one show fully filled and one with every optional field empty or missing, so decoding is checked against what the API really sends.
- **No CI:** on purpose, to keep the project to what it needs to work. The tests run locally in Xcode.

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

The code is under the MIT license. See [LICENSE](LICENSE). The show data comes from [TVmaze](https://www.tvmaze.com) under CC BY-SA, and the detail screen credits it.
