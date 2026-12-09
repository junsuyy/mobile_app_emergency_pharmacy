import 'package:apotek_darurat/controllers/location_controller.dart';
import 'package:apotek_darurat/domain/area.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/services/location_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubLocationProvider implements LocationProvider {
  _StubLocationProvider(this.result);

  LocationResult result;

  @override
  Future<LocationResult> current() async => result;
}

void main() {
  test('marks initial prompt shown only once', () {
    final LocationController controller = LocationController(
      locationProvider: _StubLocationProvider(
        const LocationFailure(LocationFailureReason.permissionDenied),
      ),
    );

    expect(controller.markInitialPromptShown(), isTrue);
    expect(controller.markInitialPromptShown(), isFalse);
  });

  test('uses GPS coordinate and labels chip "Lokasi Anda" when granted', () async {
    final Coordinate gpsPoint = Coordinate(lat: -8.6750, lng: 115.2611);
    final LocationController controller = LocationController(
      locationProvider: _StubLocationProvider(LocationSuccess(gpsPoint)),
    );

    final bool ok = await controller.requestGpsLocation();
    expect(ok, isTrue);
    expect(controller.isUsingGps, isTrue);
    expect(controller.chipLabel, 'Lokasi Anda');
    expect(controller.coordinate, gpsPoint);
    expect(controller.needsManualSelection, isFalse);
  });

  test('prompts manual selection on denied or disabled GPS and applies Area', () async {
    final LocationController controller = LocationController(
      locationProvider: _StubLocationProvider(
        const LocationFailure(LocationFailureReason.serviceDisabled),
      ),
    );

    final bool ok = await controller.requestGpsLocation();
    expect(ok, isFalse);
    expect(controller.isUsingGps, isFalse);
    expect(controller.needsManualSelection, isTrue);
    expect(controller.chipLabel, 'Pilih area');

    final Area sanur = Area.baliAreas.firstWhere((Area a) => a.name == 'Sanur');
    controller.selectArea(sanur);
    expect(controller.isUsingGps, isFalse);
    expect(controller.chipLabel, 'Sanur');
    expect(controller.coordinate, sanur.coordinate);
    expect(controller.needsManualSelection, isFalse);
  });
}
