import 'package:flutter/foundation.dart';

import '../models/quake.dart';
import '../services/quake_feed.dart';

enum FeedStatus { loading, ready, error }

@immutable
class QuakeState {
  const QuakeState({
    this.status = FeedStatus.loading,
    this.quakes = const [],
    this.minimumMagnitude = 2.5,
  });

  final FeedStatus status;
  final List<Quake> quakes;
  final double minimumMagnitude;

  List<Quake> get visibleQuakes => List.unmodifiable(
    quakes.where((quake) => quake.magnitude >= minimumMagnitude),
  );
}

class QuakeViewModel extends ChangeNotifier {
  QuakeViewModel(this._feed);

  final QuakeFeed _feed;
  QuakeState _state = const QuakeState();
  bool _loading = false;
  bool _disposed = false;

  QuakeState get state => _state;

  Future<void> load() async {
    if (_loading || _disposed) return;
    _loading = true;
    _update(FeedStatus.loading);
    try {
      final quakes = await _feed.fetch();
      _update(FeedStatus.ready, quakes: List.unmodifiable(quakes));
    } on Exception {
      _update(FeedStatus.error);
    } finally {
      _loading = false;
    }
  }

  void setMinimumMagnitude(double value) {
    if (_state.minimumMagnitude == value) return;
    _update(_state.status, minimumMagnitude: value);
  }

  void _update(
    FeedStatus status, {
    List<Quake>? quakes,
    double? minimumMagnitude,
  }) {
    // a request can finish after the screen has been closed
    if (_disposed) return;
    _state = QuakeState(
      status: status,
      quakes: quakes ?? _state.quakes,
      minimumMagnitude: minimumMagnitude ?? _state.minimumMagnitude,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
