import 'dart:math' as math;

import '../core/text_utils.dart';
import '../data/pharmacy_repository.dart';
import '../domain/medicine.dart';
import '../domain/medicine_group.dart';
import '../domain/search_target.dart';
import 'text_matcher.dart';

/// Encapsulation & composition: produces ranked generic and brand suggestions from repository data.
class MedicineSearchService {
  MedicineSearchService({
    required this._repository,
    required this._matcher,
  });

  final PharmacyRepository _repository;
  final TextMatcher _matcher;

  List<SearchTarget> suggest(String query) {
    if (TextUtils.normalize(query).isEmpty) {
      return const <SearchTarget>[];
    }

    final List<Medicine> medicines = _repository.medicines;
    final Map<MedicineGroup, List<Medicine>> byGroup =
        <MedicineGroup, List<Medicine>>{};
    for (final Medicine medicine in medicines) {
      byGroup.putIfAbsent(medicine.group, () => <Medicine>[]).add(medicine);
    }

    final List<({SearchTarget target, double score, int kindOrder})> scored =
        <({SearchTarget target, double score, int kindOrder})>[];

    for (final MapEntry<MedicineGroup, List<Medicine>> entry in byGroup.entries) {
      final double groupScore = _scoreGenericGroup(query, entry.key, entry.value);
      if (groupScore > 0) {
        scored.add((
          target: GenericTarget(entry.key),
          score: groupScore,
          kindOrder: 0,
        ));
      }
    }

    for (final Medicine medicine in medicines) {
      final double brandScore = _scoreBrand(query, medicine);
      if (brandScore > 0) {
        scored.add((
          target: BrandTarget(medicine),
          score: brandScore,
          kindOrder: 1,
        ));
      }
    }

    scored.sort((a, b) {
      final int byScore = b.score.compareTo(a.score);
      if (byScore != 0) {
        return byScore;
      }
      final int byKind = a.kindOrder.compareTo(b.kindOrder);
      if (byKind != 0) {
        return byKind;
      }
      return a.target.label.compareTo(b.target.label);
    });

    return scored.map((item) => item.target).toList(growable: false);
  }

  List<GenericTarget> popularTargets({int limit = 8}) {
    final Set<MedicineGroup> seen = <MedicineGroup>{};
    final List<GenericTarget> chips = <GenericTarget>[];
    for (final Medicine medicine in _repository.medicines) {
      if (!medicine.isPopular || !medicine.canHaveSubstitute) {
        continue;
      }
      if (seen.add(medicine.group)) {
        chips.add(GenericTarget(medicine.group));
        if (chips.length >= limit) {
          break;
        }
      }
    }
    return List<GenericTarget>.unmodifiable(chips);
  }

  double _scoreGenericGroup(
    String query,
    MedicineGroup group,
    List<Medicine> members,
  ) {
    double best = math.max(
      _matcher.score(query, group.activeIngredient),
      _matcher.score(query, '${group.activeIngredient} ${group.strength}'),
    );
    for (final Medicine member in members) {
      for (final String alias in member.aliases) {
        best = math.max(best, _matcher.score(query, alias));
      }
    }
    return best;
  }

  double _scoreBrand(String query, Medicine medicine) {
    final double brandDirect = math.max(
      _matcher.score(query, medicine.brand),
      _matcher.score(query, '${medicine.brand} ${medicine.strength}'),
    );
    // Boost direct brand matches slightly so typing a brand ranks that brand above generic entries.
    if (brandDirect > 0) {
      return brandDirect + 0.05;
    }
    double secondary = _matcher.score(query, medicine.activeIngredient);
    for (final String alias in medicine.aliases) {
      secondary = math.max(secondary, _matcher.score(query, alias));
    }
    return secondary;
  }
}
