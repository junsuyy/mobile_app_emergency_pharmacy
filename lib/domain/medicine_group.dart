/// Encapsulation: groups medicines sharing the same active ingredient, strength, and form.
class MedicineGroup {
  MedicineGroup({
    required String activeIngredient,
    required String strength,
    required String form,
  }) : activeIngredient = _requireNonEmpty(activeIngredient, 'activeIngredient'),
       strength = _requireNonEmpty(strength, 'strength'),
       form = _requireNonEmpty(form, 'form');

  final String activeIngredient;
  final String strength;
  final String form;

  String get _key =>
      '${activeIngredient.toLowerCase()}|${strength.toLowerCase()}|${form.toLowerCase()}';

  static String _requireNonEmpty(String value, String field) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, field, 'Must not be empty.');
    }
    return trimmed;
  }

  @override
  bool operator ==(Object other) {
    return other is MedicineGroup && other._key == _key;
  }

  @override
  int get hashCode => _key.hashCode;
}
