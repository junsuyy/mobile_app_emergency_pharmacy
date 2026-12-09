import 'package:flutter/foundation.dart';

import '../domain/area.dart';
import '../domain/coordinate.dart';
import '../services/location_provider.dart';

/// Inheritance & encapsulation: manages active GPS or manual Area position in memory.
class LocationController extends ChangeNotifier {
  LocationController({required this._locationProvider});

  final LocationProvider _locationProvider;

  Coordinate? _coordinate;
  Area? _selectedArea;
  bool _isUsingGps = false;
  bool _isRequesting = false;
  bool _hasPromptedInitial = false;
  bool _needsManualSelection = false;

  Coordinate? get coordinate => _coordinate;
  Area? get selectedArea => _selectedArea;
  bool get isUsingGps => _isUsingGps;
  bool get isRequesting => _isRequesting;
  bool get hasPromptedInitial => _hasPromptedInitial;
  bool get needsManualSelection => _needsManualSelection;
  bool get hasLocation => _coordinate != null;

  String get chipLabel {
    if (_isUsingGps) {
      return 'Lokasi Anda';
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
          _coordinate = coordinate;
          _selectedArea = null;
          _isUsingGps = true;
          _needsManualSelection = false;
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

  void selectArea(Area area) {
    _selectedArea = area;
    _coordinate = area.coordinate;
    _isUsingGps = false;
    _needsManualSelection = false;
    notifyListeners();
  }

  void clearManualSelectionPrompt() {
    _needsManualSelection = false;
  }
}
