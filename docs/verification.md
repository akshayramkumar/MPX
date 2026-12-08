# Verification

The following checks ran with Flutter 3.50.2 on Linux.

| Check | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | All eight Dart files formatted |
| `flutter analyze --no-pub` | No issues found |
| `flutter test --no-pub` | Seven tests passed |
| `flutter build web --no-pub --no-web-resources-cdn` | Release web build succeeded |
| Chromium smoke test | Loaded current USGS data, opened the first event, and captured the README screenshots |

The widget tests cover five user flows. The two unit tests cover immutable ViewModel state and GeoJSON parsing. The 200% scaling check uses a 320 × 640 logical-pixel viewport.

## Test run

```text
00:00 +0: loading test/feed_widget_test.dart
00:00 +0: test/feed_widget_test.dart: shows loading and then the all-feed empty state
00:00 +1: test/feed_widget_test.dart: shows loading and then the all-feed empty state
00:00 +2: test/feed_widget_test.dart: shows loading and then the all-feed empty state
00:00 +3: test/feed_widget_test.dart: shows an error and retries successfully
00:00 +4: test/feed_widget_test.dart: magnitude filter shows matching empty state and resets
00:01 +5: test/feed_widget_test.dart: opens details, animates magnitude, and swipes to the next event
00:01 +6: test/feed_widget_test.dart: feed and detail fit a narrow viewport at 200% text scaling
00:01 +7: All tests passed!
```

The iOS launch screen and icon assets are included. The app was exercised through the web build in this environment.
