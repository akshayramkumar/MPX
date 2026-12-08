# Quake Log video demo script

**Target length** — about 4 minutes.

**Before recording** — Open the live app, a demo tab running with `SCENARIO=error`, and a demo tab running with `SCENARIO=empty`. Use the commands in the README with distinct `--web-port` values if the tabs are running simultaneously. On desktop, use Chrome DevTools device mode to simulate a touch swipe, or record the gesture on the iOS simulator. Open `quake.dart`, `quake_view_model.dart`, `quake_feed.dart`, and `feed_page.dart` in your editor. Keep the error tab on the initial failure until that part of the demo.

## 0:00–0:40 — Intro and live feed

*[Show the live app. Click refresh, then scroll through the feed.]*

“Hi, I’m Akshay. My final project is Quake Log. It pulls earthquake reports from the USGS for the past seven days. The feed starts at magnitude 2.5 and sorts by newest first. Each row gives me the location, magnitude, and time in my local time zone. I can refresh with this button or pull down on the feed. While it’s fetching, the screen shows a loading indicator.”

## 0:40–1:45 — Gesture and animation

*[Tap a higher-magnitude filter briefly, then return to M 2.5+. Open an event and pause while the bar fills. Swipe left, pause, then use the Previous arrow.]*

“I added magnitude filters so I can narrow down the list. When I open an event, the detail screen shows its depth and coordinates. The first advanced feature I’ll show is gesture navigation. I can swipe left to go to the next event in the filtered list. The event counter at the bottom updates as I move through it. I can also use the arrows, which is helpful on a desktop.

“The second feature is the magnitude animation. Watch the bar as the next event comes into view. It fills to the new event’s magnitude, and the exact number is always there. If reduced motion is turned on, the bar goes straight to its final value.”

## 1:45–2:40 — Error, retry, and empty

*[Switch to the labeled error demo tab. Click Try again. Once the list appears, tap M 6.0+, tap Reset filter, then switch to the empty demo tab and tap Refresh to show its loading indicator.]*

“Here I’m using demo data to make the edge cases repeatable. This tab starts with a simulated request failure. The app explains what happened and gives me a retry button. When I retry, the request succeeds and the list comes back.

“I can also get an empty result with a working feed. These sample records are all below magnitude six, so selecting M 6.0 or higher shows ‘No matching earthquakes.’ Reset filter brings the results back. This other tab represents a successful request with zero events. It gives me a different message and a way to refresh the feed.”

## 2:40–3:40 — MVVM and async

*[Show the README diagram, then the model, ViewModel, service, and feed view. Point to the named symbols as you mention them.]*

“I split the code into a model, a ViewModel, and views. The `Quake` model holds fields like magnitude and coordinates. `QuakeViewModel` manages the request and filter. `load` uses async and await, and it publishes a new `QuakeState` when the request finishes. The state’s earthquake list is read-only. The feed page watches the ViewModel through Provider, and its callbacks call commands like `load` and `setMinimumMagnitude`.

“The USGS service makes the HTTP request and passes the response bytes to `compute` for parsing. On native Flutter, that runs the parser on a background isolate. The app uses the same parser on web.”

## 3:40–4:05 — Tests and wrap-up

*[Show the test output after running `flutter test`, then return to the live feed.]*

“I tested loading, empty results, retry, filtering, and the swipe and animation on the detail screen. I also tested the layout with larger text and added unit tests for the ViewModel state and GeoJSON parsing. That’s Quake Log. Thanks for watching.”
