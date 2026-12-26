# TVMazeApp

**Search TV shows, read their details, and keep favorites on device.**

![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 26.5+](https://img.shields.io/badge/iOS-26.5%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

TVMazeApp is a SwiftUI app that shows the fundamentals of an iOS app, built with the most recent techniques at the time of writing (iOS 26, late 2026). It is deliberately kept minimal, without extra features or third-party dependencies, so each part is quick to understand. See [TVMaze-plus](https://github.com/A-bv/TVMaze-plus) for the full-featured version.

<p align="center">
  <img src="docs/screenshots/search.png" width="190" alt="Search results for “stranger” shown as a horizontal carousel of poster cards">
  <img src="docs/screenshots/detail.png" width="190" alt="Stranger Things detail screen with poster, rating, favorite button, genres and summary">
  <img src="docs/screenshots/favorites.png" width="190" alt="Favorites tab listing two saved shows, each with its poster thumbnail, name and years">
  <img src="docs/screenshots/detail-dark.png" width="190" alt="The detail screen in dark mode">
</p>

## Features

- Search TV shows from the [TVmaze API](https://www.tvmaze.com/api).
- Read a show's details and open its website.
- Save favorites on device.
- Use the app in English or French (show details stay in English).

## Architecture

The app follows MVVM (Model, View, ViewModel):

- **Model:** the data.
- **View:** UI elements that show the data and send the user's actions to their ViewModel.
- **ViewModel:** gets the data, holds the screen's state and handles the logic behind its UI elements.
  - e.g. `SearchViewModel` loads the shows when the user submits a search, and reports an error if that fails.

A screen without logic needs no ViewModel.

On the diagram, the Screens are the Views. The Models are the data the parts pass to each other, so they have no box on the diagram.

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

</details>
<details>
<summary><b>Architecture alternatives</b></summary>

- **MVC** puts the logic in view controllers. SwiftUI has none, and logic in views cannot be tested without the UI.
- **TCA** (The Composable Architecture) sends every change through one shared store. Here the search state belongs to one screen and SwiftData shares the favorites, so that store is not needed.
- **VIPER** splits each screen into five parts. Here the screens are small, so most parts would be nearly empty.
- **Clean Architecture** adds extra layers between the screens and the data. Here there is one API and one local store, so these layers would have no work to do.

</details>

### Workflow

- **Search:** the screen asks its ViewModel, which gets the shows from the Service and maps them with the Transformer.
- **Save:** tapping the heart saves or removes the show in the Local store, and the favorites screen updates.
  - e.g. `FavoriteButton`.

### Presentation

- **Screen updates:** `@State` keeps the ViewModel alive while SwiftUI redraws the parts that changed.
- **Navigation:** a `NavigationLink` opens the detail screen, inside a `NavigationStack`. The detail screen shows the show it receives, with no ViewModel.
- **Liquid Glass (iOS 26):** Apple's see-through material, on the bars, buttons and ratings.

### Logic

- **Observation (iOS 17):** the ViewModel is `@Observable`, so the screen follows its changes.
- **Concurrency (Xcode 26):** the app's code runs on the main thread by default (`MainActor` isolation), and passes Swift 6's strict concurrency checks.
- **States:** the ViewModel is idle, loading, loaded or failed, and the screen shows each one.
- **Transformer:** turns the raw API data into what the screens show, so the screens don't depend on the API's format.
  - e.g. `ShowSearchTransformer` removes a summary's HTML tags.
- **Dependency injection:** the Service and the Session are protocols, so tests can replace them with fakes.

### Networking

- **`async/await`:** the app waits for the Web API without freezing the screen.
- **`Decodable`:** turns the JSON into networking models. The fields the Web API may leave empty are optional.
  - e.g. an empty rating shows as "N/A".
- **Errors:** a network failure stays a `URLError`, and a bad status or bad JSON is a Service error, so the screen tells a network failure from a bad answer.

### Persistence

- **SwiftData (iOS 17):** `@Model` defines a saved favorite, `@Query` reads the favorites and refreshes the views, and the model context adds and removes them, so the favorites screen needs no ViewModel.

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

- **Unit tests (Swift Testing):** the service, the ViewModel, the Transformer and the saved favorites, without internet. The ViewModel has no UI code, so tests run it directly. One test decodes an answer recorded from the real API.
- **UI tests (XCTest):** search, favorites, details, errors and French, with a fake service. Apple's accessibility audit checks every screen, except contrast on the details, text size on the welcome screen, and the search bar's clear button.
- **No CI:** on purpose, to keep the project to what it needs to work. The tests run locally in Xcode.

## Accessibility

**Grade: 2/3.** Every WCAG 2.1 AA criterion reviewed on December 27, 2026, two still open.

- **Works:** VoiceOver reads each show in one go and announces searches. Text follows the user's chosen size, up to the largest.
- **How:** Apple's components do most of the work. The app adds a few SwiftUI modifiers, and [one short file](TVMazeApp/TVMazeApp/Shared/SpokenEnglish.swift) that makes VoiceOver read English texts with an English voice.
- **To fix:** a keyboard does not reach the two links on a show's page. Some text drawn by Apple is too pale, e.g. the search bar's hint.

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

MIT. See [LICENSE](LICENSE). The show data comes from [TVmaze](https://www.tvmaze.com) under CC BY-SA, and the detail screen credits it.
