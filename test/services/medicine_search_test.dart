import 'package:apotek_darurat/data/pharmacy_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_repository.dart';
import 'package:apotek_darurat/domain/medicine.dart';
import 'package:apotek_darurat/domain/pharmacy.dart';
import 'package:apotek_darurat/domain/search_target.dart';
import 'package:apotek_darurat/domain/stock_entry.dart';
import 'package:apotek_darurat/services/medicine_search_service.dart';
import 'package:apotek_darurat/services/text_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

class _SeedDataSource implements PharmacyDataSource {
  @override
  Future<List<Pharmacy>> loadPharmacies() async => const <Pharmacy>[];

  @override
  Future<List<StockEntry>> loadStock() async => const <StockEntry>[];

  @override
  Future<List<Medicine>> loadMedicines() async {
    return <Medicine>[
      OverTheCounterMedicine(
        id: 'md01',
        brand: 'Sanmol',
        activeIngredient: 'Paracetamol',
        strength: '500 mg',
        form: 'Tablet',
        aliases: const <String>['Parasetamol'],
        isPopular: true,
      ),
      OverTheCounterMedicine(
        id: 'md02',
        brand: 'Panadol',
        activeIngredient: 'Paracetamol',
        strength: '500 mg',
        form: 'Tablet',
        isPopular: false,
      ),
      OverTheCounterMedicine(
        id: 'md03',
        brand: 'Promag',
        activeIngredient: 'Antasida',
        strength: '200 mg',
        form: 'Tablet kunyah',
        isPopular: true,
      ),
      OverTheCounterMedicine(
        id: 'md05',
        brand: 'Pharolit',
        activeIngredient: 'Oralit',
        strength: '200 ml',
        form: 'Serbuk',
        isPopular: true,
      ),
      OverTheCounterMedicine(
        id: 'md06',
        brand: 'OBH Combi',
        activeIngredient: 'Obat batuk',
        strength: '100 ml',
        form: 'Sirup',
        isPopular: true,
      ),
      OverTheCounterMedicine(
        id: 'md07',
        brand: 'Decolgen',
        activeIngredient: 'Obat flu',
        strength: '4 tablet',
        form: 'Tablet',
        isPopular: true,
      ),
      OverTheCounterMedicine(
        id: 'md08',
        brand: 'Mylanta',
        activeIngredient: 'Obat maag',
        strength: '150 ml',
        form: 'Sirup',
        isPopular: true,
      ),
      OverTheCounterMedicine(
        id: 'md09',
        brand: 'Entrostop',
        activeIngredient: 'Obat diare',
        strength: '650 mg',
        form: 'Tablet',
        isPopular: true,
      ),
      OverTheCounterMedicine(
        id: 'md10',
        brand: 'Proris',
        activeIngredient: 'Ibuprofen',
        strength: '400 mg',
        form: 'Kaplet',
        isPopular: true,
      ),
      PrescriptionMedicine(
        id: 'md04',
        brand: 'Amoxsan',
        activeIngredient: 'Amoxicillin',
        strength: '500 mg',
        form: 'Kapsul',
        isPopular: true,
      ),
    ];
  }
}

void main() {
  late MedicineSearchService service;

  setUp(() async {
    final PharmacyRepository repository = PharmacyRepository(
      dataSource: _SeedDataSource(),
    );
    await repository.load();
    service = MedicineSearchService(
      repository: repository,
      matcher: const FuzzyMatcher(),
    );
  });

  test('typing "para" returns one generic group and matching brands', () {
    final List<SearchTarget> targets = service.suggest('para');
    final List<GenericTarget> generics = targets.whereType<GenericTarget>().toList();
    final List<BrandTarget> brands = targets.whereType<BrandTarget>().toList();

    expect(generics, hasLength(1));
    expect(generics.first.group.activeIngredient, 'Paracetamol');
    expect(targets.first, isA<GenericTarget>());
    expect(brands.map((BrandTarget b) => b.medicine.brand), containsAll(<String>['Sanmol', 'Panadol']));
  });

  test('typing brand name ranks that brand first regardless of case', () {
    final List<SearchTarget> lower = service.suggest('sanmol');
    final List<SearchTarget> mixed = service.suggest('sAnMoL');

    expect(lower, isNotEmpty);
    expect(lower.first, isA<BrandTarget>());
    expect((lower.first as BrandTarget).medicine.brand, 'Sanmol');
    expect((mixed.first as BrandTarget).medicine.brand, 'Sanmol');
  });

  test('typo "paracetmol" still returns Paracetamol suggestions', () {
    final List<SearchTarget> targets = service.suggest('paracetmol');
    expect(targets, isNotEmpty);
    expect(
      targets.whereType<GenericTarget>().any(
        (GenericTarget g) => g.group.activeIngredient == 'Paracetamol',
      ),
      isTrue,
    );
  });

  test('returns 8 popular OTC chips and ignores prescription drugs', () {
    final List<GenericTarget> chips = service.popularTargets(limit: 8);
    expect(chips, hasLength(8));
    expect(
      chips.any((GenericTarget c) => c.group.activeIngredient == 'Amoxicillin'),
      isFalse,
    );
  });
}
