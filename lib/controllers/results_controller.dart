import 'package:flutter/foundation.dart';

import '../core/app_rules.dart';
import '../data/pharmacy_data_source.dart';
import '../data/pharmacy_repository.dart';
import '../domain/coordinate.dart';
import '../domain/search_result.dart';
import '../domain/search_target.dart';
import '../services/pharmacy_search_service.dart';
import 'results_state.dart';

/// Encapsulation & inheritance: manages pharmacy search filters, radius, and result states.
class ResultsController extends ChangeNotifier {
  ResultsController({
    required this._repository,
    required this._searchService,
  });

  final PharmacyRepository _repository;
  final PharmacySearchService _searchService;

  SearchTarget? _target;
  Coordinate? _origin;
  bool _openNowOnly = true;
  int _radiusKm = AppRules.radiusStepsKm.first;
  ResultsState _state = const ResultsLoading();

  SearchTarget? get target => _target;
  Coordinate? get origin => _origin;
  bool get openNowOnly => _openNowOnly;
  int get radiusKm => _radiusKm;
  ResultsState get state => _state;

  Future<void> loadResults({
    required SearchTarget target,
    required Coordinate origin,
  }) async {
    _target = target;
    _origin = origin;
    _openNowOnly = true;
    _radiusKm = AppRules.radiusStepsKm.first;

    if (!_repository.isLoaded) {
      _state = const ResultsLoading();
      notifyListeners();
      try {
        await _repository.load();
      } on DataLoadException {
        _state = const ResultsEmpty();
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
    if (_target != null && _origin != null && _repository.isLoaded) {
      _runSearch();
    }
    notifyListeners();
  }

  void setRadiusKm(int radiusKm) {
    if (_radiusKm == radiusKm) {
      return;
    }
    _radiusKm = radiusKm;
    if (_target != null && _origin != null && _repository.isLoaded) {
      _runSearch();
    }
    notifyListeners();
  }

  void _runSearch() {
    final SearchTarget? target = _target;
    final Coordinate? origin = _origin;
    if (target == null || origin == null) {
      _state = const ResultsEmpty();
      return;
    }

    final List<SearchResult> results = _searchService.search(
      target: target,
      origin: origin,
      radiusKm: _radiusKm,
      openNowOnly: _openNowOnly,
    );
    _state = results.isEmpty
        ? const ResultsEmpty()
        : ResultsData(results, searchedAt: _searchService.currentTime());
  }
}
