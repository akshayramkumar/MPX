import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/quake.dart';

abstract interface class QuakeFeed {
  Future<List<Quake>> fetch();
}

class UsgsFeed implements QuakeFeed {
  const UsgsFeed();

  @override
  Future<List<Quake>> fetch() async {
    final uri = Uri.https(
      'earthquake.usgs.gov',
      '/earthquakes/feed/v1.0/summary/2.5_week.geojson',
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw const FormatException('Could not read the USGS feed');
    }

    // parse the full feed off the UI isolate on native platforms
    return compute(parseQuakes, response.bodyBytes);
  }
}

List<Quake> parseQuakes(Uint8List bytes) {
  final data = jsonDecode(utf8.decode(bytes));
  if (data is! Map || data['features'] is! List) {
    throw const FormatException('Invalid USGS feed');
  }

  final features = data['features'] as List;
  final quakes = <Quake>[];
  for (final feature in features) {
    if (feature is! Map) continue;
    final id = feature['id'];
    final properties = feature['properties'];
    final geometry = feature['geometry'];
    if (id is! String || properties is! Map || geometry is! Map) continue;
    if (properties['type'] != 'earthquake') continue;

    final coordinates = geometry['coordinates'];
    final magnitude = properties['mag'];
    final time = properties['time'];
    if (magnitude is! num ||
        time is! int ||
        coordinates is! List ||
        coordinates.length < 3 ||
        coordinates.take(3).any((value) => value is! num)) {
      continue;
    }

    final place = properties['place'];
    quakes.add(
      Quake(
        id: id,
        place: place is String && place.trim().isNotEmpty
            ? place
            : 'Location unavailable',
        magnitude: magnitude.toDouble(),
        time: DateTime.fromMillisecondsSinceEpoch(time, isUtc: true),
        longitude: (coordinates[0] as num).toDouble(),
        latitude: (coordinates[1] as num).toDouble(),
        depth: (coordinates[2] as num).toDouble(),
      ),
    );
  }
  quakes.sort((a, b) => b.time.compareTo(a.time));
  return quakes;
}

// these scenarios are only available with --dart-define=DEMO=true
class DemoFeed implements QuakeFeed {
  DemoFeed(this.scenario);

  final String scenario;
  int _requests = 0;

  @override
  Future<List<Quake>> fetch() async {
    _requests++;
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (scenario == 'error' && _requests == 1) {
      throw const FormatException('Simulated connection failure');
    }
    if (scenario == 'empty') return const [];
    return List.generate(
      3,
      (i) => Quake(
        id: 'demo-$i',
        place: [
          'Off the Oregon coast',
          'Southern Alaska',
          'Central California',
        ][i],
        magnitude: [5.2, 3.8, 2.9][i],
        time: DateTime.utc(2026, 12, 1, 14 - i),
        latitude: [44.12, 61.22, 36.81][i],
        longitude: [-126.74, -149.9, -121.41][i],
        depth: [12.4, 39.8, 6.1][i],
      ),
    );
  }
}
