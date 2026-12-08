import '../domain/medicine.dart';
import '../domain/pharmacy.dart';
import '../domain/stock_entry.dart';
import 'pharmacy_data_source.dart';

/// Encapsulation & composition: loads data once via PharmacyDataSource and caches it in memory.
class PharmacyRepository {
  PharmacyRepository({required this._dataSource});

  final PharmacyDataSource _dataSource;

  bool _loaded = false;
  Future<void>? _loading;
  List<Pharmacy> _pharmacies = const <Pharmacy>[];
  List<Medicine> _medicines = const <Medicine>[];
  List<StockEntry> _stocks = const <StockEntry>[];
  Map<String, Pharmacy> _pharmacyById = const <String, Pharmacy>{};

  bool get isLoaded => _loaded;

  List<Pharmacy> get pharmacies {
    _ensureLoaded();
    return _pharmacies;
  }

  List<Medicine> get medicines {
    _ensureLoaded();
    return _medicines;
  }

  List<StockEntry> get stocks {
    _ensureLoaded();
    return _stocks;
  }

  Future<void> load() {
    if (_loaded) {
      return Future<void>.value();
    }
    return _loading ??= _loadOnce();
  }

  Future<void> _loadOnce() async {
    try {
      final (
        List<Pharmacy> loadedPharmacies,
        List<Medicine> loadedMedicines,
        List<StockEntry> loadedStocks,
      ) = await (
        _dataSource.loadPharmacies(),
        _dataSource.loadMedicines(),
        _dataSource.loadStock(),
      ).wait;

      _pharmacies = List<Pharmacy>.unmodifiable(loadedPharmacies);
      _medicines = List<Medicine>.unmodifiable(loadedMedicines);
      _stocks = List<StockEntry>.unmodifiable(loadedStocks);
      _pharmacyById = <String, Pharmacy>{
        for (final Pharmacy pharmacy in _pharmacies) pharmacy.id: pharmacy,
      };
      _loaded = true;
    } finally {
      _loading = null;
    }
  }

  Pharmacy? pharmacyById(String id) {
    _ensureLoaded();
    return _pharmacyById[id];
  }

  List<StockEntry> stockForMedicine(String medicineId) {
    _ensureLoaded();
    return _stocks
        .where((StockEntry entry) => entry.medicineId == medicineId)
        .toList(growable: false);
  }

  void _ensureLoaded() {
    if (!_loaded) {
      throw StateError('PharmacyRepository has not been loaded yet.');
    }
  }
}
