import 'package:geolocator/geolocator.dart';

import '../domain/coordinate.dart';

/// Abstraction: represents the outcome of resolving a user position in memory.
sealed class LocationResult {
  const LocationResult();
}

/// Polymorphism: represents a successfully resolved geographic coordinate.
class LocationSuccess extends LocationResult {
  const LocationSuccess(this.coordinate);

  final Coordinate coordinate;
}

enum LocationFailureReason {
  permissionDenied,
  permissionDeniedForever,
  serviceDisabled,
  error,
}

/// Polymorphism: represents an unsuccessful location lookup without throwing to callers.
class LocationFailure extends LocationResult {
  const LocationFailure(this.reason);

  final LocationFailureReason reason;
}

/// Abstraction: defines the contract for obtaining the user's current coordinate.
abstract class LocationProvider {
  Future<LocationResult> current();
}

/// Polymorphism: fetches device GPS position via geolocator without persisting coordinates.
class GpsLocationProvider implements LocationProvider {
  const GpsLocationProvider();

  @override
  Future<LocationResult> current() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationFailure(LocationFailureReason.serviceDisabled);
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return const LocationFailure(LocationFailureReason.permissionDenied);
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationFailure(
          LocationFailureReason.permissionDeniedForever,
        );
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }

      if (position == null) {
        return const LocationFailure(LocationFailureReason.error);
      }

      return LocationSuccess(
        Coordinate(lat: position.latitude, lng: position.longitude),
      );
    } catch (_) {
      return const LocationFailure(LocationFailureReason.error);
    }
  }
}
