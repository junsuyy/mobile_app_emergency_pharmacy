import 'package:flutter/foundation.dart';

import '../domain/area.dart';
import '../domain/coordinate.dart';
import '../services/location_provider.dart';

/// Inheritance & encapsulation: manages active GPS or manual Area position in memory.
class LocationController extends ChangeNotifier {
  LocationController({
    required this._locationProvider,
    this.labelResolver,
  });

  final LocationProvider _locationProvider;
  final AreaLabelResolver? labelResolver;

  Coordinate? _coordinate;
  Area? _selectedArea;
  String? _gpsLabel;
  bool _isUsingGps = false;
  bool _isRequesting = false;
  bool _hasPromptedInitial = false;
  bool _needsManualSelection = false;
  int _lookupGeneration = 0;

  Coordinate? get coordinate => _coordinate;
  Area? get selectedArea => _selectedArea;
  String? get gpsLabel => _gpsLabel;
  bool get isUsingGps => _isUsingGps;
  bool get isRequesting => _isRequesting;
  bool get hasPromptedInitial => _hasPromptedInitial;
  bool get needsManualSelection => _needsManualSelection;
  bool get hasLocation => _coordinate != null;

  String get chipLabel {
    if (_isUsingGps) {
      return _gpsLabel ?? 'Lokasi Anda';
    }
    return _selectedArea?.name ?? 'Pilih area';
  }

  bool markInitialPromptShown() {
    if (_hasPromptedInitial) {
      return false;
    }
    _hasPromptedInitial = true;
    return true;
  }

  Future<bool> requestGpsLocation() async {
    if (_isRequesting) {
      return false;
    }
    _isRequesting = true;
    _needsManualSelection = false;
    notifyListeners();

    try {
      final LocationResult result = await _locationProvider.current();
      switch (result) {
        case LocationSuccess(:final Coordinate coordinate):
          final int generation = ++_lookupGeneration;
          _coordinate = coordinate;
          _selectedArea = null;
          _gpsLabel = AreaLabelResolver.nearestAreaName(coordinate);
          _isUsingGps = true;
          _needsManualSelection = false;
          if (labelResolver != null) {
            _resolveAccurateLabel(coordinate, generation);
          }
          return true;
        case LocationFailure():
          _isUsingGps = false;
          _needsManualSelection = true;
          return false;
      }
    } finally {
      _isRequesting = false;
      notifyListeners();
    }
  }

  Future<void> _resolveAccurateLabel(
    Coordinate coordinate,
    int generation,
  ) async {
    final String? resolved = await labelResolver!.resolveLabel(coordinate);
    if (resolved == null ||
        !_isUsingGps ||
        _lookupGeneration != generation ||
        resolved == _gpsLabel) {
      return;
    }
    _gpsLabel = resolved;
    notifyListeners();
  }

  void selectArea(Area area) {
    _lookupGeneration++;
    _selectedArea = area;
    _gpsLabel = null;
    _coordinate = area.coordinate;
    _isUsingGps = false;
    _needsManualSelection = false;
    notifyListeners();
  }

  void clearManualSelectionPrompt() {
    _needsManualSelection = false;
  }
}
