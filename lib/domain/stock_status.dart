import '../core/app_rules.dart';

/// Encapsulation: maps stock quantities to availability tiers defined in AppRules.
enum StockStatus {
  tersedia('Tersedia'),
  terbatas('Stok terbatas'),
  habis('Habis');

  const StockStatus(this.label);

  final String label;

  static StockStatus fromQuantity(int quantity) {
    if (quantity < 0) {
      throw ArgumentError.value(quantity, 'quantity', 'Stock quantity cannot be negative.');
    }
    if (quantity == 0) {
      return StockStatus.habis;
    }
    if (quantity <= AppRules.maxLimitedStock) {
      return StockStatus.terbatas;
    }
    return StockStatus.tersedia;
  }
}
