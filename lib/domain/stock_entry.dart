import '../core/app_rules.dart';
import 'stock_status.dart';

/// Encapsulation: enforces non-negative stock quantities and computes 24-hour freshness.
class StockEntry {
  StockEntry({
    required String pharmacyId,
    required String medicineId,
    required this.quantity,
    required this.updatedAt,
  }) : pharmacyId = _requireId(pharmacyId, 'pharmacyId'),
       medicineId = _requireId(medicineId, 'medicineId') {
    if (quantity < 0) {
      throw ArgumentError.value(quantity, 'quantity', 'Stock quantity cannot be negative.');
    }
  }

  final String pharmacyId;
  final String medicineId;
  final int quantity;
  final DateTime updatedAt;

  StockStatus get status => StockStatus.fromQuantity(quantity);

  bool isStale(DateTime now) {
    return now.difference(updatedAt) > AppRules.staleThreshold;
  }

  static String _requireId(String value, String field) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, field, 'Must not be empty.');
    }
    return trimmed;
  }
}
