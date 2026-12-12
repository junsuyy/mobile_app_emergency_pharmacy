import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/coordinate.dart';

typedef RouteJsonFetcher = Future<Map<String, dynamic>> Function(Uri uri);

/// Encapsulation: stores immutable route points, distance, and whether path is straight-line.
class RoutePath {
  RoutePath({
    required List<Coordinate> points,
    required this.distanceKm,
    required this.isStraightLine,
    this.roadRouteUnavailable = false,
  }) : points = List<Coordinate>.unmodifiable(points) {
    if (this.points.length < 2) {
      throw ArgumentError('RoutePath requires at least two points.');
    }
    if (distanceKm.isNaN || distanceKm < 0) {
      throw ArgumentError.value(
        distanceKm,
        'distanceKm',
        'Must be non-negative.',
      );
    }
  }

  final List<Coordinate> points;
  final double distanceKm;
  final bool isStraightLine;
  final bool roadRouteUnavailable;
}

/// Abstraction: resolves route geometry between user origin and destination coordinate.
abstract class RouteProvider {
  const RouteProvider();

  Future<RoutePath> route({
    required Coordinate origin,
    required Coordinate destination,
  });
}

/// Polymorphism: builds a direct two-point straight line route between origin and destination.
class StraightLineRouteProvider extends RouteProvider {
  const StraightLineRouteProvider();

  @override
  Future<RoutePath> route({
    required Coordinate origin,
    required Coordinate destination,
  }) async {
    return RoutePath(
      points: <Coordinate>[origin, destination],
      distanceKm: origin.distanceKmTo(destination),
      isStraightLine: true,
    );
  }
}

/// Polymorphism: resolves road geometry via public OSRM API with straight-line fallback.
class OsrmRouteProvider extends RouteProvider {
  const OsrmRouteProvider({
    this.timeout = const Duration(seconds: 5),
    this.fetchJson,
  });

  final Duration timeout;
  final RouteJsonFetcher? fetchJson;

  @override
  Future<RoutePath> route({
    required Coordinate origin,
    required Coordinate destination,
  }) async {
    try {
      final Uri uri = Uri.https(
        'router.project-osrm.org',
        '/route/v1/driving/${origin.lng},${origin.lat};${destination.lng},${destination.lat}',
        const <String, String>{
          'overview': 'full',
          'geometries': 'geojson',
        },
      );
      final Map<String, dynamic> payload =
          await (fetchJson ?? _defaultFetchJson)(uri).timeout(timeout);
      return _parsePayload(payload);
    } catch (_) {
      return RoutePath(
        points: <Coordinate>[origin, destination],
        distanceKm: origin.distanceKmTo(destination),
        isStraightLine: true,
        roadRouteUnavailable: true,
      );
    }
  }

  Future<Map<String, dynamic>> _defaultFetchJson(Uri uri) async {
    final HttpClient client = HttpClient()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request = await client.getUrl(uri).timeout(timeout);
      request.headers.set(HttpHeaders.userAgentHeader, 'ApotekDarurat/1.0');
      final HttpClientResponse response =
          await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('OSRM status ${response.statusCode}', uri: uri);
      }
      final String body = await response.transform(utf8.decoder).join();
      final Object? decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid OSRM JSON object.');
      }
      return decoded;
    } finally {
      client.close(force: true);
    }
  }

  RoutePath _parsePayload(Map<String, dynamic> payload) {
    if (payload['code'] != 'Ok') {
      throw const FormatException('OSRM route unavailable.');
    }
    final Object? rawRoutes = payload['routes'];
    if (rawRoutes is! List<dynamic> || rawRoutes.isEmpty) {
      throw const FormatException('Empty OSRM routes.');
    }
    final Object? first = rawRoutes.first;
    if (first is! Map<String, dynamic>) {
      throw const FormatException('Invalid route entry.');
    }
    final Object? rawDistance = first['distance'];
    if (rawDistance is! num || rawDistance < 0) {
      throw const FormatException('Invalid route distance.');
    }
    final Object? geometry = first['geometry'];
    if (geometry is! Map<String, dynamic>) {
      throw const FormatException('Missing route geometry.');
    }
    final Object? rawCoords = geometry['coordinates'];
    if (rawCoords is! List<dynamic> || rawCoords.length < 2) {
      throw const FormatException('Insufficient route coordinates.');
    }

    final List<Coordinate> points = <Coordinate>[];
    for (final Object? entry in rawCoords) {
      if (entry is! List<dynamic> || entry.length < 2) {
        continue;
      }
      final Object? lng = entry[0];
      final Object? lat = entry[1];
      if (lat is num && lng is num) {
        points.add(Coordinate(lat: lat.toDouble(), lng: lng.toDouble()));
      }
    }

    return RoutePath(
      points: points,
      distanceKm: rawDistance.toDouble() / 1000.0,
      isStraightLine: false,
    );
  }
}
