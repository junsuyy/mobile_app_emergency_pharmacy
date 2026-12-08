import 'medicine.dart';
import 'pharmacy.dart';
import 'stock_entry.dart';

/// Composition: pairs a matching Pharmacy, Medicine, and StockEntry with computed distance and open state.
class SearchResult {
  SearchResult({
    required this.pharmacy,
    required this.medicine,
    required this.stockEntry,
    required this.distanceKm,
    required this.isOpen,
  }) {
    if (distanceKm.isNaN || distanceKm.isInfinite || distanceKm < 0) {
      throw ArgumentError.value(distanceKm, 'distanceKm', 'Distance must be non-negative.');
    }
  }

  final Pharmacy pharmacy;
  final Medicine medicine;
  final StockEntry stockEntry;
  final double distanceKm;
  final bool isOpen;
}
