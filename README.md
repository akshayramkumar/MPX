# Quake Log

Quake Log is a Flutter app for browsing recent earthquakes. It shows a live list from the USGS, lets you filter by minimum magnitude, and makes it easy to compare nearby entries in the list without going back and reopening each one.

| Earthquake feed | Event detail |
| --- | --- |
| ![Quake Log feed](docs/feed.png) | ![Quake Log event detail](docs/detail.png) |

## Run it

Install Flutter 3.47 or newer and Chrome. The web build and tests were verified with Flutter 3.50.2. From the project folder:

```sh
flutter pub get
flutter run -d chrome
```

For the iOS simulator on macOS, open Simulator, check the device ID with `flutter devices`, and use `flutter run -d <simulator-id>`. The repository includes the iOS project and launch storyboard.

```sh
flutter analyze
flutter test
flutter build web
```

The runtime dependencies are `provider` for data binding, `http` for the USGS request, and `material_ui` for Material widgets. Tests use `flutter_test`.

## Data and screen states

The default app requests the [USGS M2.5+ GeoJSON feed for the past week](https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/2.5_week.geojson) on startup and on refresh. It uses no API key. Events are sorted newest first. Times are displayed in the device's local time, depth is shown in kilometers, and coordinates are shown in degrees.

The app has a loading indicator, a retry button for request failures, and separate empty messages for an empty feed and a filter with no matches. Pull down or use the refresh button to fetch again. For a repeatable presentation, stop the previous run and use one of the commands below. Demo builds show a **DEMO DATA** label.

| Scenario | Launch command |
| --- | --- |
| Sample data and filter empty state | `flutter run -d chrome --dart-define=DEMO=true` |
| Error, then successful retry | `flutter run -d chrome --dart-define=DEMO=true --dart-define=SCENARIO=error` |
| Feed empty state | `flutter run -d chrome --dart-define=DEMO=true --dart-define=SCENARIO=empty` |

## MVVM

```mermaid
flowchart TD
    View["Views · FeedPage and QuakeDetail"]
    VM["ViewModel · QuakeViewModel"]
    State["Immutable state · QuakeState"]
    Model["Model · Quake"]
    Feed["Service · QuakeFeed"]
    View -->|load and setMinimumMagnitude| VM
    VM -->|publishes through Provider| State
    State -->|rebuilds bound view| View
    VM -->|fetches asynchronously| Feed
    Feed -->|returns list| Model
    State -->|holds| Model
```

`Quake` stores event data. `QuakeViewModel` owns the feed request and filtering and publishes immutable snapshots. The feed view subscribes through Provider and sends commands through button and refresh callbacks. Opening an event passes a read-only snapshot of the filtered list into the detail route. The GeoJSON parser runs through `compute()`, which uses a background isolate on native Flutter. On Flutter web, `compute()` runs on the browser event loop.

## Advanced features

- **Gesture.** Swipe horizontally on the detail screen to compare earthquake events in the current filtered list. Previous and Next buttons also work with a mouse or keyboard.
- **Animation.** On each active detail page, the magnitude bar fills to reflect the event's magnitude on a 0–10 display. The number is always visible. Reduced-motion settings remove the bar animation.

The feed uses wrapping filters, scrollable content, and a capped content width on larger screens. The detail screen keeps navigation controls visible while its content scrolls. The app has a dark theme with high-contrast text, custom icons, and a matching launch screen.

## Tests and demo

Five widget tests exercise loading, empty results, errors, retry, filtering, detail navigation, swipe, the magnitude animation, and layout at 200% text scaling. The two unit tests cover ViewModel state and filtering, and GeoJSON parsing. The [verification log](docs/verification.md) records the results. See [the demo script](DEMO_SCRIPT.md) for a recording walkthrough.
