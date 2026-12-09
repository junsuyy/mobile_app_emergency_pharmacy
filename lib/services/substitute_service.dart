import '../data/pharmacy_repository.dart';
import '../domain/medicine.dart';
import '../domain/search_target.dart';

/// Encapsulation: finds same-group over-the-counter substitute brands and blocks prescription substitutes.
class SubstituteService {
  const SubstituteService({required this._repository});

  final PharmacyRepository _repository;

  List<Medicine> findSubstitutes(SearchTarget target) {
    if (target is! BrandTarget) {
      return const <Medicine>[];
    }

    final Medicine searched = target.medicine;
    if (!searched.canHaveSubstitute) {
      return const <Medicine>[];
    }

    final List<Medicine> candidates = _repository.medicines
        .where(
          (Medicine medicine) =>
              medicine.id != searched.id &&
              medicine.group == searched.group &&
              medicine.canHaveSubstitute,
        )
        .toList(growable: false);

    candidates.sort((Medicine a, Medicine b) => a.brand.compareTo(b.brand));
    return candidates;
  }
}
