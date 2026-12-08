import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quake_log/main.dart';
import 'package:quake_log/models/quake.dart';
import 'package:quake_log/services/quake_feed.dart';

final events = [
  Quake(
    id: '1',
    place: 'Oregon coast',
    magnitude: 5.2,
    time: DateTime.utc(2026),
    latitude: 44,
    longitude: -126,
    depth: 12,
  ),
  Quake(
    id: '2',
    place: 'Southern Alaska',
    magnitude: 3.8,
    time: DateTime.utc(2026),
    latitude: 61,
    longitude: -149,
    depth: 39,
  ),
];

class TestFeed implements QuakeFeed {
  TestFeed(this.getQuakes);

  final Future<List<Quake>> Function() getQuakes;

  @override
  Future<List<Quake>> fetch() => getQuakes();
}

void main() {
  testWidgets('shows loading and then the all-feed empty state', (
    tester,
  ) async {
    final pending = Completer<List<Quake>>();
    await tester.pumpWidget(QuakeLog(feed: TestFeed(() => pending.future)));
    expect(find.text('Loading earthquakes'), findsOneWidget);
    pending.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('No earthquakes in the feed'), findsOneWidget);
  });

  testWidgets('shows an error and retries successfully', (tester) async {
    var requests = 0;
    await tester.pumpWidget(
      QuakeLog(
        feed: TestFeed(() async {
          if (++requests == 1) throw const FormatException();
          return events;
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t load earthquakes'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Oregon coast'), findsOneWidget);
    expect(requests, 2);
  });

  testWidgets('magnitude filter shows matching empty state and resets', (
    tester,
  ) async {
    await tester.pumpWidget(QuakeLog(feed: TestFeed(() async => events)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('M 6.0+'));
    await tester.pumpAndSettle();
    expect(find.text('No matching earthquakes'), findsOneWidget);
    await tester.tap(find.text('Reset filter'));
    await tester.pumpAndSettle();
    expect(find.text('Oregon coast'), findsOneWidget);
    expect(find.text('Southern Alaska'), findsOneWidget);
  });

  testWidgets(
    'opens details, animates magnitude, and swipes to the next event',
    (tester) async {
      await tester.pumpWidget(QuakeLog(feed: TestFeed(() async => events)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oregon coast'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final progress = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator).first,
      );
      expect(progress.value, inExclusiveRange(0, 0.52));
      await tester.pumpAndSettle();
      expect(find.text('Earthquake details'), findsOneWidget);
      expect(find.text('Event 1 of 2'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-700, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Event 2 of 2'), findsOneWidget);
      expect(find.text('Southern Alaska'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous earthquake'));
      await tester.pumpAndSettle();
      expect(find.text('Event 1 of 2'), findsOneWidget);
    },
  );

  testWidgets('feed and detail fit a narrow viewport at 200% text scaling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(QuakeLog(feed: TestFeed(() async => events)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Oregon coast'),
      140,
      scrollable: find.byType(Scrollable),
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Oregon coast')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oregon coast'));
    await tester.pumpAndSettle();
    expect(find.text('Earthquake details'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Coordinates'),
      170,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(tester.takeException(), isNull);
  });
}
