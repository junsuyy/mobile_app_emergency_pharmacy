import '../domain/search_result.dart';

/// Abstraction & inheritance: sealed base state for pharmacy search results.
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

/// Inheritance: indicates no matching in-stock pharmacies were found.
final class ResultsEmpty extends ResultsState {
  const ResultsEmpty();
}
