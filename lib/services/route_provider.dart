import '../domain/coordinate.dart';

/// Encapsulation: stores immutable route points, distance, and whether path is straight-line.
class RoutePath {
  RoutePath({
    required List<Coordinate> points,
    required this.distanceKm,
    required this.isStraightLine,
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
