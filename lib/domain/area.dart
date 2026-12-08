import 'coordinate.dart';

/// Encapsulation: represents a manual Bali location preset with validated name and Coordinate.
class Area {
  Area({required String name, required this.coordinate})
    : name = _requireName(name);

  final String name;
  final Coordinate coordinate;

  static final List<Area> baliAreas = List<Area>.unmodifiable(<Area>[
    Area(name: 'Denpasar', coordinate: Coordinate(lat: -8.6500, lng: 115.2167)),
    Area(name: 'Mangupura', coordinate: Coordinate(lat: -8.5439, lng: 115.1700)),
    Area(name: 'Sanur', coordinate: Coordinate(lat: -8.6750, lng: 115.2611)),
    Area(name: 'Kuta', coordinate: Coordinate(lat: -8.7255, lng: 115.1779)),
    Area(name: 'Nusa Dua', coordinate: Coordinate(lat: -8.8017, lng: 115.2239)),
    Area(name: 'Canggu', coordinate: Coordinate(lat: -8.6399, lng: 115.1436)),
    Area(name: 'Ubud', coordinate: Coordinate(lat: -8.5098, lng: 115.2654)),
    Area(name: 'Gianyar', coordinate: Coordinate(lat: -8.5367, lng: 115.3314)),
    Area(name: 'Tabanan', coordinate: Coordinate(lat: -8.5450, lng: 115.1200)),
    Area(name: 'Semarapura', coordinate: Coordinate(lat: -8.5346, lng: 115.4022)),
    Area(name: 'Bangli', coordinate: Coordinate(lat: -8.3347, lng: 115.3441)),
    Area(name: 'Amlapura', coordinate: Coordinate(lat: -8.4500, lng: 115.6167)),
    Area(name: 'Singaraja', coordinate: Coordinate(lat: -8.1120, lng: 115.0882)),
    Area(name: 'Negara', coordinate: Coordinate(lat: -8.3569, lng: 114.6169)),
  ]);

  static String _requireName(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, 'name', 'Must not be empty.');
    }
    return trimmed;
  }
}
