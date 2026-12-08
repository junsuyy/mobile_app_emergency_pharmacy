import 'coordinate.dart';
import 'opening_hours.dart';

/// Composition & encapsulation: combines validated pharmacy metadata with Coordinate and OpeningHours.
class Pharmacy {
  Pharmacy({
    required String id,
    required String name,
    required String address,
    required String phone,
    required this.coordinate,
    required this.openingHours,
    required String region,
    this.isSynthetic = false,
  }) : id = _requireText(id, 'id'),
       name = _requireText(name, 'name'),
       address = _requireText(address, 'address'),
       phone = _requireText(phone, 'phone'),
       region = _requireText(region, 'region');

  final String id;
  final String name;
  final String address;
  final String phone;
  final Coordinate coordinate;
  final OpeningHours openingHours;
  final String region;
  final bool isSynthetic;

  static String _requireText(String value, String field) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, field, 'Must not be empty.');
    }
    return trimmed;
  }
}
