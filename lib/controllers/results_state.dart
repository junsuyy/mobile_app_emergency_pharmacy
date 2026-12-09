import '../domain/medicine.dart';
import '../domain/search_result.dart';

/// Abstraction & inheritance: sealed base state covering every search result outcome.
sealed class ResultsState {
  const ResultsState();
}

/// Inheritance: represents active loading of pharmacy search results.
final class ResultsLoading extends ResultsState {
  const ResultsLoading();
}

/// Inheritance: holds ranked in-stock pharmacy results for display.
final class ResultsData extends ResultsState {
  const ResultsData(this.results, {required this.searchedAt});

  final List<SearchResult> results;
  final DateTime searchedAt;
}

/// Inheritance: indicates zero results with optional radius expansion and substitute brands.
final class ResultsEmpty extends ResultsState {
  const ResultsEmpty({
    required this.targetLabel,
    required this.radiusKm,
    required this.openNowOnly,
    required this.canHaveSubstitute,
    this.nextRadiusKm,
    this.substitutes = const <Medicine>[],
  });

  final String targetLabel;
  final int radiusKm;
  final bool openNowOnly;
  final bool canHaveSubstitute;
  final int? nextRadiusKm;
  final List<Medicine> substitutes;
}

/// Inheritance: indicates search cannot calculate distance until location or area is chosen.
final class ResultsLocationNeeded extends ResultsState {
  const ResultsLocationNeeded();
}

/// Inheritance: indicates user coordinate lies outside the Bali service bounding box.
final class ResultsOutsideCoverage extends ResultsState {
  const ResultsOutsideCoverage();
}

/// Inheritance: represents a recoverable data-loading failure when preparing results.
final class ResultsError extends ResultsState {
  const ResultsError(this.message);

  final String message;
}
