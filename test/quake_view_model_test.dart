import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quake_log/models/quake.dart';
import 'package:quake_log/services/quake_feed.dart';
import 'package:quake_log/view_models/quake_view_model.dart';

class PendingFeed implements QuakeFeed {
  final result = Completer<List<Quake>>();
  int calls = 0;

  @override
  Future<List<Quake>> fetch() {
    calls++;
    return result.future;
  }
}

void main() {
  test(
    'load publishes immutable snapshots and keeps the selected filter',
    () async {
      final feed = PendingFeed();
      final model = QuakeViewModel(feed);
      addTearDown(model.dispose);

      final previous = model.state;
      final loading = model.load();
      await model.load();
      expect(feed.calls, 1);
      model.setMinimumMagnitude(4);

      final quakes = [
        Quake(
          id: 'a',
          place: 'Oregon',
          magnitude: 5,
          time: DateTime.utc(2026),
          latitude: 44,
          longitude: -126,
          depth: 12,
        ),
        Quake(
          id: 'b',
          place: 'Alaska',
          magnitude: 3,
          time: DateTime.utc(2026),
          latitude: 61,
          longitude: -149,
          depth: 39,
        ),
      ];
      feed.result.complete(quakes);
      await loading;
      quakes.clear();
      expect(previous.status, FeedStatus.loading);
      expect(previous.minimumMagnitude, 2.5);
      expect(model.state.status, FeedStatus.ready);
      expect(model.state.quakes.length, 2);
      expect(model.state.visibleQuakes.single.id, 'a');
      expect(() => model.state.quakes.clear(), throwsUnsupportedError);
    },
  );

  test('parser reads GeoJSON coordinates and orders newest first', () {
    Map<String, Object> event(String id, int time) => {
      'id': id,
      'properties': {
        'type': 'earthquake',
        'mag': 5,
        'time': time,
        'place': 'Perú',
      },
      'geometry': {
        'coordinates': [-70.2, -14.5, 23.1],
      },
    };
    final data = utf8.encode(
      jsonEncode({
        'features': [event('old', 100), null, event('new', 200)],
      }),
    );
    final parsed = parseQuakes(data);
    expect(parsed.map((quake) => quake.id), ['new', 'old']);
    expect(parsed.first.place, 'Perú');
    expect(parsed.first.latitude, -14.5);
    expect(parsed.first.longitude, -70.2);
    expect(parsed.first.depth, 23.1);
    expect(() => parseQuakes(utf8.encode('{}')), throwsFormatException);
  });
}
