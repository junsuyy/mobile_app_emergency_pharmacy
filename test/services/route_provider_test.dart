import 'dart:io';

import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/services/route_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StraightLineRouteProvider returns two points and Haversine distance', () async {
    final Coordinate origin = Coordinate(lat: -8.6750, lng: 115.2611);
    final Coordinate destination = Coordinate(lat: -8.6680, lng: 115.2060);
    const StraightLineRouteProvider provider = StraightLineRouteProvider();

    final RoutePath path = await provider.route(
      origin: origin,
      destination: destination,
    );

    expect(path.points, <Coordinate>[origin, destination]);
    expect(path.isStraightLine, isTrue);
    expect(path.distanceKm, closeTo(origin.distanceKmTo(destination), 1e-9));
  });

  test('non-UI layers do not import flutter_map or latlong2', () {
    for (final String dirPath in <String>[
      'lib/domain',
      'lib/data',
      'lib/services',
      'lib/controllers',
    ]) {
      final Directory dir = Directory(dirPath);
      for (final FileSystemEntity entity in dir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) {
          continue;
        }
        final String content = entity.readAsStringSync();
        expect(content, isNot(contains('package:flutter_map')));
        expect(content, isNot(contains('package:latlong2')));
      }
    }
  });
}
