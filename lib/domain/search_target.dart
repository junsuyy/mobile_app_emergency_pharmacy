import 'medicine.dart';
import 'medicine_group.dart';

/// Abstraction: represents a user-selected search target matched polymorphically against medicines.
sealed class SearchTarget {
  const SearchTarget();

  String get label;
  bool matches(Medicine medicine);
}

/// Polymorphism: matches any medicine belonging to the same MedicineGroup.
class GenericTarget extends SearchTarget {
  const GenericTarget(this.group);

  final MedicineGroup group;

  @override
  String get label => '${group.activeIngredient} ${group.strength} (${group.form})';

  @override
  bool matches(Medicine medicine) => medicine.group == group;
}

/// Polymorphism: matches only a single medicine brand by id.
class BrandTarget extends SearchTarget {
  const BrandTarget(this.medicine);

  final Medicine medicine;

  @override
  String get label => '${medicine.brand} (${medicine.activeIngredient} ${medicine.strength})';

  @override
  bool matches(Medicine candidate) => candidate.id == medicine.id;
}
