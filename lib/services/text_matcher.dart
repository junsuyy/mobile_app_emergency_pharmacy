import 'dart:math' as math;

import '../core/text_utils.dart';

/// Abstraction: defines a scoring contract for matching search queries against target strings.
abstract class TextMatcher {
  double score(String query, String target);
}

/// Polymorphism: scores exact, prefix, word-prefix, and substring matches after normalization.
class ContainsMatcher implements TextMatcher {
  const ContainsMatcher();

  @override
  double score(String query, String target) {
    final String q = TextUtils.normalize(query);
    final String t = TextUtils.normalize(target);
    if (q.isEmpty || t.isEmpty) {
      return 0.0;
    }
    if (t == q) {
      return 1.0;
    }
    if (t.startsWith(q)) {
      return 0.9;
    }
    for (final String word in t.split(' ')) {
      if (word.startsWith(q)) {
        return 0.8;
      }
    }
    if (t.contains(q)) {
      return 0.65;
    }
    return 0.0;
  }
}

/// Polymorphism: extends substring matching with small edit-distance tolerance for typos.
class FuzzyMatcher implements TextMatcher {
  const FuzzyMatcher({ContainsMatcher? baseMatcher})
    : _baseMatcher = baseMatcher ?? const ContainsMatcher();

  final ContainsMatcher _baseMatcher;

  @override
  double score(String query, String target) {
    final double directScore = _baseMatcher.score(query, target);
    if (directScore > 0) {
      return directScore;
    }

    final String q = TextUtils.normalize(query);
    final String t = TextUtils.normalize(target);
    if (q.length < 3 || t.isEmpty) {
      return 0.0;
    }

    final int maxEdits = q.length >= 6 ? 2 : 1;
    int bestDistance = maxEdits + 1;

    for (final String word in t.split(' ')) {
      if (word.isEmpty) {
        continue;
      }
      bestDistance = math.min(bestDistance, _editDistance(q, word));

      // Also compare against word prefix so partial typos like "paracetmol" match "paracetamol".
      if (word.length > q.length) {
        final int prefixEnd = math.min(word.length, q.length + 1);
        bestDistance = math.min(
          bestDistance,
          _editDistance(q, word.substring(0, prefixEnd)),
        );
      }
    }

    if (bestDistance > maxEdits) {
      return 0.0;
    }
    return bestDistance == 1 ? 0.45 : 0.30;
  }

  static int _editDistance(String a, String b) {
    if ((a.length - b.length).abs() > 2) {
      return 99;
    }
    List<int> prev = List<int>.generate(b.length + 1, (int i) => i);
    List<int> curr = List<int>.filled(b.length + 1, 0);

    for (int i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (int j = 1; j <= b.length; j++) {
        final int cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final List<int> swap = prev;
      prev = curr;
      curr = swap;
    }
    return prev[b.length];
  }
}
