import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:geolocator/geolocator.dart';

import '../core/app_rules.dart';
import '../domain/area.dart';
import '../domain/coordinate.dart';

typedef ReverseGeocodeFetcher = Future<Map<String, dynamic>> Function(Uri uri);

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
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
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

/// Encapsulation: resolves human-readable area labels via OSM Nominatim with Bali offline fallback.
class AreaLabelResolver {
  const AreaLabelResolver({
    this.timeout = const Duration(seconds: 4),
    this.fetchJson,
  });

  final Duration timeout;
  final ReverseGeocodeFetcher? fetchJson;

  static String? nearestAreaName(Coordinate coordinate) {
    if (!AppRules.isWithinBali(coordinate.lat, coordinate.lng)) {
      return null;
    }
    Area nearest = Area.baliAreas.first;
    double bestDistance = coordinate.distanceKmTo(nearest.coordinate);
    for (final Area area in Area.baliAreas.skip(1)) {
      final double distance = coordinate.distanceKmTo(area.coordinate);
      if (distance < bestDistance) {
        bestDistance = distance;
        nearest = area;
      }
    }
    return nearest.name;
  }

  Future<String?> resolveLabel(Coordinate coordinate) async {
    final String? offlineFallback = nearestAreaName(coordinate);
    try {
      final Uri uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/reverse',
        <String, String>{
          'format': 'jsonv2',
          'lat': '${coordinate.lat}',
          'lon': '${coordinate.lng}',
          'zoom': '14',
          'addressdetails': '1',
          'accept-language': 'id',
        },
      );
      final Map<String, dynamic> payload =
          await (fetchJson ?? _defaultFetchJson)(uri).timeout(timeout);
      final Object? rawAddress = payload['address'];
      if (rawAddress is Map<String, dynamic>) {
        final String? parsed = _pickLocality(rawAddress);
        if (parsed != null) {
          return parsed;
        }
      }
    } catch (_) {
      // Keep offline area label fallback when reverse geocoding fails.
    }
    return offlineFallback;
  }

  String? _pickLocality(Map<String, dynamic> address) {
    const List<String> keys = <String>[
      'suburb',
      'village',
      'town',
      'city_district',
      'city',
      'county',
      'state',
    ];
    for (final String key in keys) {
      final Object? raw = address[key];
      if (raw is! String) {
        continue;
      }
      final String cleaned = raw
          .trim()
          .replaceFirst(
            RegExp(r'^(Kecamatan|Kelurahan|Desa)\s+', caseSensitive: false),
            '',
          )
          .trim();
      if (cleaned.isNotEmpty) {
        return cleaned;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> _defaultFetchJson(Uri uri) async {
    final HttpClient client = HttpClient()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request =
          await client.getUrl(uri).timeout(timeout);
      request.headers.set(HttpHeaders.userAgentHeader, 'ApotekDarurat/1.0');
      final HttpClientResponse response =
          await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Nominatim status ${response.statusCode}', uri: uri);
      }
      final String body = await response.transform(utf8.decoder).join();
      final Object? decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid reverse geocode payload.');
      }
      return decoded;
    } finally {
      client.close(force: true);
    }
  }
}
