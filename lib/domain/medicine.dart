import 'medicine_group.dart';

/// Inheritance: base abstraction defining shared medicine fields and polymorphic substitute rules.
abstract class Medicine {
  Medicine({
    required String id,
    required String brand,
    required String activeIngredient,
    required String strength,
    required String form,
    List<String> aliases = const <String>[],
    this.isPopular = false,
  }) : id = _requireNonEmpty(id, 'id'),
       brand = _requireNonEmpty(brand, 'brand'),
       group = MedicineGroup(
         activeIngredient: activeIngredient,
         strength: strength,
         form: form,
       ),
       aliases = List<String>.unmodifiable(
         aliases.map((String a) => a.trim()).where((String a) => a.isNotEmpty),
       );

  final String id;
  final String brand;
  final MedicineGroup group;
  final List<String> aliases;
  final bool isPopular;

  String get activeIngredient => group.activeIngredient;
  String get strength => group.strength;
  String get form => group.form;

  String get category;
  bool get canHaveSubstitute;
  String? get warningText;

  static String _requireNonEmpty(String value, String field) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, field, 'Must not be empty.');
    }
    return trimmed;
  }
}

/// Polymorphism: over-the-counter medicine allowing same-group substitutes without recipe warning.
class OverTheCounterMedicine extends Medicine {
  OverTheCounterMedicine({
    required super.id,
    required super.brand,
    required super.activeIngredient,
    required super.strength,
    required super.form,
    super.aliases,
    super.isPopular,
  });

  @override
  String get category => 'bebas';

  @override
  bool get canHaveSubstitute => true;

  @override
  String? get warningText => null;
}

/// Polymorphism: prescription medicine disallowing substitutes and requiring pharmacy confirmation.
class PrescriptionMedicine extends Medicine {
  PrescriptionMedicine({
    required super.id,
    required super.brand,
    required super.activeIngredient,
    required super.strength,
    required super.form,
    super.aliases,
    super.isPopular,
  });

  @override
  String get category => 'resep';

  @override
  bool get canHaveSubstitute => false;

  @override
  String? get warningText =>
      'Obat ini perlu resep dokter. Hubungi apotek sebelum datang.';
}
