import 'package:flutter/foundation.dart';

import '../core/text_utils.dart';
import '../data/pharmacy_data_source.dart';
import '../data/pharmacy_repository.dart';
import '../domain/search_target.dart';
import '../services/medicine_search_service.dart';

/// Inheritance & encapsulation: holds home search query, suggestions, and popular chips state.
class MedicineSearchController extends ChangeNotifier {
  MedicineSearchController({
    required this._repository,
    required this._searchService,
  });

  final PharmacyRepository _repository;
  final MedicineSearchService _searchService;

  bool _isLoading = false;
  String? _loadError;
  String _query = '';
  List<SearchTarget> _suggestions = const <SearchTarget>[];
  List<GenericTarget> _popularTargets = const <GenericTarget>[];

  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  String get query => _query;
  List<SearchTarget> get suggestions => _suggestions;
  List<GenericTarget> get popularTargets => _popularTargets;
  bool get hasQuery => TextUtils.normalize(_query).isNotEmpty;
  bool get showNotFound =>
      !_isLoading && _loadError == null && hasQuery && _suggestions.isEmpty;

  Future<void> initialize() async {
    if (_isLoading) {
      return;
    }
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      await _repository.load();
      _popularTargets = _searchService.popularTargets(limit: 8);
      _suggestions = hasQuery ? _searchService.suggest(_query) : const <SearchTarget>[];
    } on DataLoadException catch (error) {
      _loadError = error.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    _suggestions = _repository.isLoaded && hasQuery
        ? _searchService.suggest(_query)
        : const <SearchTarget>[];
    notifyListeners();
  }

  void clearQuery() {
    updateQuery('');
  }
}
