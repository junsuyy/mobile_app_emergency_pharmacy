import 'package:flutter/foundation.dart';

import '../core/app_rules.dart';
import '../data/pharmacy_data_source.dart';
import '../data/pharmacy_repository.dart';
import '../domain/coordinate.dart';
import '../domain/medicine.dart';
import '../domain/search_result.dart';
import '../domain/search_target.dart';
import '../services/pharmacy_search_service.dart';
import '../services/substitute_service.dart';
import 'results_state.dart';

export '../services/pharmacy_search_service.dart' show NearbyPharmacy;

/// Encapsulation & inheritance: manages search filters, Bali bounds checks, empty fallbacks, and substitutes.
class ResultsController extends ChangeNotifier {
  ResultsController({
    required this._repository,
    required this._searchService,
    SubstituteService? substituteService,
  }) : _substituteService =
           substituteService ?? SubstituteService(repository: _repository);

  final PharmacyRepository _repository;
  final PharmacySearchService _searchService;
  final SubstituteService _substituteService;

  SearchTarget? _target;
  Coordinate? _origin;
  bool _openNowOnly = true;
  int _radiusKm = AppRules.radiusStepsKm.first;
  ResultsState _state = const ResultsLoading();
  String? _directoryLoadError;

  SearchTarget? get target => _target;
  Coordinate? get origin => _origin;
  bool get openNowOnly => _openNowOnly;
  int get radiusKm => _radiusKm;
  ResultsState get state => _state;
  bool get isDataLoaded => _repository.isLoaded;
  String? get directoryLoadError => _directoryLoadError;

  Future<void> ensureDataLoaded() async {
    if (_repository.isLoaded) {
      if (_directoryLoadError != null) {
        _directoryLoadError = null;
        notifyListeners();
      }
      return;
    }
    _directoryLoadError = null;
    try {
      await _repository.load();
    } catch (error) {
      _directoryLoadError = error is DataLoadException
          ? error.message
          : 'Data tidak bisa dimuat. Buka ulang aplikasi.';
    }
    notifyListeners();
  }

  List<NearbyPharmacy> nearbyPharmacies({
    required Coordinate origin,
    int? radiusKm,
    bool openNowOnly = false,
    bool only24Hours = false,
  }) {
    if (!_repository.isLoaded || !AppRules.isWithinBali(origin.lat, origin.lng)) {
      return const <NearbyPharmacy>[];
    }
    return _searchService.listNearby(
      origin: origin,
      radiusKm: radiusKm,
      openNowOnly: openNowOnly,
      only24Hours: only24Hours,
    );
  }

  Future<void> loadResults({
    required SearchTarget target,
    Coordinate? origin,
  }) async {
    _target = target;
    _origin = origin;
    _openNowOnly = true;
    _radiusKm = AppRules.radiusStepsKm.first;

    await _ensureLoadedAndRun();
  }

  Future<void> retry() async {
    await _ensureLoadedAndRun();
  }

  Future<void> _ensureLoadedAndRun() async {
    if (_origin == null) {
      _state = const ResultsLocationNeeded();
      notifyListeners();
      return;
    }

    if (!_repository.isLoaded) {
      _state = const ResultsLoading();
      notifyListeners();
      try {
        await _repository.load();
      } catch (error) {
        final String message = error is DataLoadException
            ? error.message
            : 'Gagal memuat data apotek. Coba lagi.';
        _state = ResultsError(message);
        notifyListeners();
        return;
      }
    }

    _runSearch();
    notifyListeners();
  }

  void setOpenNowOnly(bool value) {
    if (_openNowOnly == value) {
      return;
    }
    _openNowOnly = value;
    if (_target != null && _repository.isLoaded) {
      _runSearch();
    }
    notifyListeners();
  }

  void setRadiusKm(int radiusKm) {
    if (_radiusKm == radiusKm) {
      return;
    }
    _radiusKm = radiusKm;
    if (_target != null && _repository.isLoaded) {
      _runSearch();
    }
    notifyListeners();
  }

  void expandToNextRadius() {
    if (_state case ResultsEmpty(:final int? nextRadiusKm)) {
      if (nextRadiusKm != null) {
        setRadiusKm(nextRadiusKm);
      }
    }
  }

  void selectSubstitute(Medicine medicine) {
    _target = BrandTarget(medicine);
    if (_repository.isLoaded) {
      _runSearch();
    }
    notifyListeners();
  }

  void _runSearch() {
    final SearchTarget? target = _target;
    final Coordinate? origin = _origin;
    if (origin == null) {
      _state = const ResultsLocationNeeded();
      return;
    }
    if (!AppRules.isWithinBali(origin.lat, origin.lng)) {
      _state = const ResultsOutsideCoverage();
      return;
    }
    if (target == null) {
      _state = const ResultsError('Obat belum dipilih.');
      return;
    }

    final List<SearchResult> results = _searchService.search(
      target: target,
      origin: origin,
      radiusKm: _radiusKm,
      openNowOnly: _openNowOnly,
    );
    if (results.isNotEmpty) {
      _state = ResultsData(
        results,
        searchedAt: _searchService.currentTime(),
      );
      return;
    }

    final List<Medicine> substitutes = _substituteService
        .findSubstitutes(target)
        .where(
          (Medicine candidate) => _searchService
              .search(
                target: BrandTarget(candidate),
                origin: origin,
                radiusKm: _radiusKm,
                openNowOnly: _openNowOnly,
              )
              .isNotEmpty,
        )
        .toList(growable: false);

    _state = ResultsEmpty(
      targetLabel: target.label,
      radiusKm: _radiusKm,
      openNowOnly: _openNowOnly,
      canHaveSubstitute: target is BrandTarget && target.medicine.canHaveSubstitute,
      nextRadiusKm: _findNextRadiusKm(_radiusKm),
      substitutes: substitutes,
    );
  }

  int? _findNextRadiusKm(int currentKm) {
    for (final int step in AppRules.radiusStepsKm) {
      if (step > currentKm) {
        return step;
      }
    }
    return null;
  }
}
