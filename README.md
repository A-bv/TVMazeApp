# TVMazeApp

**An iOS app that helps you look up TV shows and keep your favorites.**

![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 26.5+](https://img.shields.io/badge/iOS-26.5%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

Kept small on purpose, with no third-party library, so each part of an iOS app is quick to understand. See [TVMaze-plus](https://github.com/A-bv/TVMaze-plus) for the full version. The data comes from the [TVmaze API](https://www.tvmaze.com/api).

<p align="center">
  <img src="docs/screenshots/search.png" width="190" alt="Search results for “stranger” shown as a horizontal carousel of poster cards">
  <img src="docs/screenshots/detail.png" width="190" alt="Stranger Things detail screen with poster, rating, favorite button, genres and summary">
  <img src="docs/screenshots/favorites.png" width="190" alt="Favorites tab listing two saved shows, each with its poster thumbnail, name and years">
  <img src="docs/screenshots/detail-dark.png" width="190" alt="The detail screen in dark mode">
</p>

## Features

- **Search:** find a show by its name.
- **Details:** read its rating, genres and summary, and open its website.
- **Favorites:** save the shows you like on the iPhone.

The app runs on iPhone and iPad, in English and French. The details of a show stay in English.

## Architecture

MVVM stands for **Model** (the data), **View** (what the user sees) and **ViewModel** (the logic behind a screen).

<p align="center">
  <a href="docs/architecture-dark.png">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.png">
      <img src="docs/architecture-light.png" width="100%" alt="MVVM architecture diagram: when the app starts, the App starts the Views and creates the ViewModel and the Local store. Views read and save in the Local store and send actions to their ViewModel. The ViewModel maps data with the Transformer and asks the Service for data. The Service sends requests through the Session, which reaches the Web API over HTTPS.">
    </picture>
  </a>
  <br>
  <sub>Full size: <a href="docs/architecture-light.png">light</a> · <a href="docs/architecture-dark.png">dark</a></sub>
</p>

<details>
<summary><b>Built with</b></summary>

**Framework:** imported code that calls the app. **External:** a service outside the app.

<table>
  <tr><th>From</th><th>Kind</th><th>Part</th><th>Name</th><th>Used for</th></tr>
  <tr>
    <th>Apple</th>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="docs/tags/framework-dark.svg"><img src="docs/tags/framework-light.svg" alt="Framework"></picture></td>
    <td>Views</td>
    <td><a href="https://developer.apple.com/documentation/uikit">UIKit</a></td>
    <td>Colors the hint in the search field.</td>
  </tr>
  <tr>
    <th>TVmaze</th>
    <td><picture><source media="(prefers-color-scheme: dark)" srcset="docs/tags/external-dark.svg"><img src="docs/tags/external-light.svg" alt="External"></picture></td>
    <td>Web API</td>
    <td><a href="https://www.tvmaze.com/api">TVmaze API</a></td>
    <td>Provides the shows.</td>
  </tr>
</table>

</details>

<details>
<summary><b>Architecture alternatives</b></summary>

- **MVC:** made for view controllers, which SwiftUI doesn't have.
- **Views without ViewModels:** fewer files, but the logic can't be tested without the screen.
- **TCA** (The Composable Architecture): one store for the whole app, but the Local store already shares the favorites.
- **Clean Architecture:** an extra layer between the ViewModel and the data, which would mostly pass calls along.

</details>

<details>
<summary><b>Example workflow: saving a show</b></summary>

1. The user searches for a name. The **View** tells its **ViewModel**.
2. The **ViewModel** asks the **Service** for the shows.
3. The **Service** sends the request through the **Session**, which reaches the **Web API**.
4. The **Transformer** turns the answer into the app's own data, and the **View** shows it.
5. The user taps the heart. The **View** saves the show in the **Local store**.

</details>

## Technical choices

### Concurrency

- **`async/await`:** the app stays responsive during a long task, e.g. a search.
- **`@MainActor` by default (Xcode 26):** the app's code stays on the main thread, where screens update.
- **Swift 6:** the compiler rejects code where two threads could change the same data at once.

### Dependency injection

An object receives what it needs, instead of creating it.

- **How:** the **ViewModel** receives its **Service**, which receives its **Session**.
- **Why:** thanks to protocols, tests can replace the real service with a fake one.

## Tests

- **Unit tests (Swift Testing):** the search, the calls to the API and the saved favorites, without the internet.
- **UI tests (XCTest):** the main actions, errors and French, with Apple's accessibility audit on every screen, except for a few checks.
- **No CI:** the tests run in Xcode, to keep the project small.

## Accessibility

Meets every [WCAG 2.1 AA](https://www.w3.org/WAI/WCAG21/quickref/) criterion, self-assessed on December 29, 2026.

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

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

MIT. See [LICENSE](LICENSE). The show data comes from [TVmaze](https://www.tvmaze.com) under CC BY-SA, and the detail screen credits it.
