import 'dart:math' as math;

/// Encapsulation: validates geographic coordinates and hides Haversine distance calculation.
class Coordinate {
  Coordinate({required this.lat, required this.lng}) {
    if (lat.isNaN || lat < -90 || lat > 90) {
      throw RangeError.range(lat, -90, 90, 'lat');
    }
    if (lng.isNaN || lng < -180 || lng > 180) {
      throw RangeError.range(lng, -180, 180, 'lng');
    }
  }

  static const double _earthRadiusKm = 6371.0;

  final double lat;
  final double lng;

  double distanceKmTo(Coordinate other) {
    final double dLat = _toRadians(other.lat - lat);
    final double dLng = _toRadians(other.lng - lng);
    final double a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_toRadians(lat)) *
            math.cos(_toRadians(other.lat)) *
            math.pow(math.sin(dLng / 2), 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);

  @override
  bool operator ==(Object other) {
    return other is Coordinate && other.lat == lat && other.lng == lng;
  }

  @override
  int get hashCode => Object.hash(lat, lng);
}
