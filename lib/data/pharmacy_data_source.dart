import '../domain/medicine.dart';
import '../domain/pharmacy.dart';
import '../domain/stock_entry.dart';

/// Abstraction: defines the data access contract for loading pharmacies, medicines, and stock.
abstract class PharmacyDataSource {
  Future<List<Pharmacy>> loadPharmacies();
  Future<List<Medicine>> loadMedicines();
  Future<List<StockEntry>> loadStock();
}

/// Encapsulation: represents a recoverable failure while loading or parsing data sources.
class DataLoadException implements Exception {
  DataLoadException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null ? 'DataLoadException: $message' : 'DataLoadException: $message ($cause)';
}
