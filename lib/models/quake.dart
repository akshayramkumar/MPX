class Quake {
  const Quake({
    required this.id,
    required this.place,
    required this.magnitude,
    required this.time,
    required this.latitude,
    required this.longitude,
    required this.depth,
  });

  final String id;
  final String place;
  final double magnitude;
  final DateTime time;
  final double latitude;
  final double longitude;
  final double depth;
}
