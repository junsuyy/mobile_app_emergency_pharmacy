import '../data/pharmacy_repository.dart';
import '../domain/coordinate.dart';
import '../domain/medicine.dart';
import '../domain/pharmacy.dart';
import '../domain/search_result.dart';
import '../domain/search_target.dart';
import '../domain/stock_entry.dart';
import 'app_clock.dart';
import 'ranking_strategy.dart';

/// Encapsulation: filters in-stock pharmacies within radius and delegates sorting to RankingStrategy.
class PharmacySearchService {
  const PharmacySearchService({
    required this._repository,
    required this._clock,
    this._strategy = const NearestFirstStrategy(),
  });

  final PharmacyRepository _repository;
  final AppClock _clock;
  final RankingStrategy _strategy;

  DateTime currentTime() => _clock.now();

  List<SearchResult> search({
    required SearchTarget target,
    required Coordinate origin,
    required int radiusKm,
    bool openNowOnly = true,
  }) {
    final DateTime now = _clock.now();
    final Map<String, Medicine> matchingMedicines = <String, Medicine>{
      for (final Medicine medicine in _repository.medicines)
        if (target.matches(medicine)) medicine.id: medicine,
    };

    if (matchingMedicines.isEmpty) {
      return const <SearchResult>[];
    }

    // Keep one best in-stock entry per pharmacy when searching a generic group.
    final Map<String, SearchResult> bestByPharmacy = <String, SearchResult>{};

    for (final StockEntry entry in _repository.stocks) {
      if (entry.quantity <= 0) {
        continue;
      }
      final Medicine? medicine = matchingMedicines[entry.medicineId];
      if (medicine == null) {
        continue;
      }
      final Pharmacy? pharmacy = _repository.pharmacyById(entry.pharmacyId);
      if (pharmacy == null) {
        continue;
      }

      final double distanceKm = origin.distanceKmTo(pharmacy.coordinate);
      if (distanceKm > radiusKm) {
        continue;
      }

      final bool isOpen = pharmacy.openingHours.isOpenAt(now);
      if (openNowOnly && !isOpen) {
        continue;
      }

      final SearchResult candidate = SearchResult(
        pharmacy: pharmacy,
        medicine: medicine,
        stockEntry: entry,
        distanceKm: distanceKm,
        isOpen: isOpen,
      );

      final SearchResult? existing = bestByPharmacy[pharmacy.id];
      if (existing == null || _isBetterStock(candidate, existing)) {
        bestByPharmacy[pharmacy.id] = candidate;
      }
    }

    return _strategy.rank(bestByPharmacy.values.toList());
  }

  bool _isBetterStock(SearchResult candidate, SearchResult current) {
    final int qtyDiff = candidate.stockEntry.quantity.compareTo(
      current.stockEntry.quantity,
    );
    if (qtyDiff != 0) {
      return qtyDiff > 0;
    }
    return candidate.stockEntry.updatedAt.isAfter(current.stockEntry.updatedAt);
  }
}
