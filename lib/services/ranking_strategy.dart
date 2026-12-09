import '../domain/search_result.dart';

/// Abstraction: defines how pharmacy search results are ordered.
abstract class RankingStrategy {
  const RankingStrategy();

  List<SearchResult> rank(List<SearchResult> results);
}

/// Polymorphism: ranks results by ascending distance and alphabetical pharmacy name.
class NearestFirstStrategy extends RankingStrategy {
  const NearestFirstStrategy();

  @override
  List<SearchResult> rank(List<SearchResult> results) {
    final List<SearchResult> sorted = List<SearchResult>.of(results);
    sorted.sort((SearchResult a, SearchResult b) {
      final int distanceOrder = a.distanceKm.compareTo(b.distanceKm);
      if (distanceOrder != 0) {
        return distanceOrder;
      }
      return a.pharmacy.name.compareTo(b.pharmacy.name);
    });
    return sorted;
  }
}
