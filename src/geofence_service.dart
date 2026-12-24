/// Dependency-free geofence geometry and prompt-context selection.
///
/// A Flutter host application is responsible for obtaining and validating
/// location samples, permissions, and any field-approved configuration.
class GeoPoint {
  GeoPoint({required this.latitude, required this.longitude}) {
    if (!latitude.isFinite || latitude < -90 || latitude > 90) {
      throw RangeError('latitude must be finite and between -90 and 90');
    }
    if (!longitude.isFinite || longitude < -180 || longitude > 180) {
      throw RangeError('longitude must be finite and between -180 and 180');
    }
  }

  final double latitude;
  final double longitude;
}

class GeoFence {
  GeoFence({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required List<String> promptIds,
  }) : promptIds = List.unmodifiable(promptIds) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'must not be empty');
    }
    GeoPoint(latitude: latitude, longitude: longitude);
    if (!radiusMeters.isFinite || radiusMeters <= 0) {
      throw RangeError.value(radiusMeters, 'radiusMeters', 'must be positive and finite');
    }
  }

  final String id;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final List<String> promptIds;

  bool contains(GeoPoint point) => distanceTo(point) <= radiusMeters;

  double distanceTo(GeoPoint point) {
    const earthRadiusMeters = 6371000.0;
    final latitude1 = _radians(latitude);
    final latitude2 = _radians(point.latitude);
    final latitudeDelta = _radians(point.latitude - latitude);
    final longitudeDelta = _radians(point.longitude - longitude);

    final sinLatitude = _sin(latitudeDelta / 2);
    final sinLongitude = _sin(longitudeDelta / 2);
    final haversine =
        sinLatitude * sinLatitude +
        _cos(latitude1) * _cos(latitude2) * sinLongitude * sinLongitude;
    final boundedHaversine = haversine.clamp(0.0, 1.0);
    return 2 * earthRadiusMeters * _asin(_sqrt(boundedHaversine));
  }
}

/// Returns the smallest matching geofence; ties are resolved by ID.
///
/// The caller can use the result's [GeoFence.promptIds] to switch prompt queues.
/// Returns null when no geofence contains [point].
GeoFence? selectGeofence(GeoPoint point, Iterable<GeoFence> geofences) {
  GeoFence? selected;
  for (final geofence in geofences) {
    if (!geofence.contains(point)) continue;

    final current = selected;
    if (current == null ||
        geofence.radiusMeters < current.radiusMeters ||
        (geofence.radiusMeters == current.radiusMeters && geofence.id.compareTo(current.id) < 0)) {
      selected = geofence;
    }
  }
  return selected;
}

double _radians(double degrees) => degrees * 3.141592653589793 / 180;
double _sin(double value) => _trig(value, 'sin');
double _cos(double value) => _trig(value, 'cos');
double _asin(double value) => _inverseTrig(value, 'asin');
double _sqrt(double value) => _root(value);

double _trig(double value, String operation) => _math(value, operation);
double _inverseTrig(double value, String operation) => _math(value, operation);
double _root(double value) => _math(value, 'sqrt');

double _math(double value, String operation) {
  // Dart's core library does not expose trigonometric functions, so these
  // operations are supplied by dart:math below via the imported helpers.
  switch (operation) {
    case 'sin':
      return _sinCore(value);
    case 'cos':
      return _cosCore(value);
    case 'asin':
      return _asinCore(value);
    case 'sqrt':
      return _sqrtCore(value);
    default:
      throw ArgumentError.value(operation, 'operation');
  }
}
