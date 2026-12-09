import 'package:apotek_darurat/controllers/results_controller.dart';
import 'package:apotek_darurat/controllers/results_state.dart';
import 'package:apotek_darurat/data/pharmacy_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_repository.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/domain/medicine.dart';
import 'package:apotek_darurat/domain/medicine_group.dart';
import 'package:apotek_darurat/domain/opening_hours.dart';
import 'package:apotek_darurat/domain/pharmacy.dart';
import 'package:apotek_darurat/domain/search_target.dart';
import 'package:apotek_darurat/domain/stock_entry.dart';
import 'package:apotek_darurat/services/app_clock.dart';
import 'package:apotek_darurat/services/pharmacy_search_service.dart';
import 'package:apotek_darurat/services/substitute_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeClock implements AppClock {
  const _FakeClock(this.fixedNow);

  final DateTime fixedNow;

  @override
  DateTime now() => fixedNow;
}

class _FakeDataSource implements PharmacyDataSource {
  const _FakeDataSource({
    required this.pharmacies,
    required this.medicines,
    required this.stocks,
    this.shouldThrow = false,
  });

  final List<Pharmacy> pharmacies;
  final List<Medicine> medicines;
  final List<StockEntry> stocks;
  final bool shouldThrow;

  @override
  Future<List<Pharmacy>> loadPharmacies() async {
    if (shouldThrow) {
      throw DataLoadException('Gagal memuat data apotek.');
    }
    return pharmacies;
  }

  @override
  Future<List<Medicine>> loadMedicines() async => medicines;

  @override
  Future<List<StockEntry>> loadStock() async => stocks;
}

void main() {
  final DateTime demoNight = DateTime(2026, 5, 1, 1, 0);
  final Coordinate sanur = Coordinate(lat: -8.6750, lng: 115.2611);
  final Coordinate jakarta = Coordinate(lat: -6.2088, lng: 106.8456);

  final OverTheCounterMedicine sanmol = OverTheCounterMedicine(
    id: 'md01',
    brand: 'Sanmol',
    activeIngredient: 'Paracetamol',
    strength: '500 mg',
    form: 'Tablet',
  );
  final OverTheCounterMedicine biogesic = OverTheCounterMedicine(
    id: 'md11',
    brand: 'Biogesic',
    activeIngredient: 'Paracetamol',
    strength: '500 mg',
    form: 'Tablet',
  );
  final OverTheCounterMedicine differentStrength = OverTheCounterMedicine(
    id: 'md99',
    brand: 'Tempra',
    activeIngredient: 'Paracetamol',
    strength: '120 mg/5 ml',
    form: 'Sirup',
  );
  final PrescriptionMedicine amoxsan = PrescriptionMedicine(
    id: 'md04',
    brand: 'Amoxsan',
    activeIngredient: 'Amoxicillin',
    strength: '500 mg',
    form: 'Kapsul',
  );
  final PrescriptionMedicine amoxGenericBrand = PrescriptionMedicine(
    id: 'md14',
    brand: 'Amoxil',
    activeIngredient: 'Amoxicillin',
    strength: '500 mg',
    form: 'Kapsul',
  );
  final OverTheCounterMedicine paracetamolRxLookalike = OverTheCounterMedicine(
    id: 'md98',
    brand: 'OtherGroup',
    activeIngredient: 'Amoxicillin',
    strength: '500 mg',
    form: 'Kapsul',
  );

  final Pharmacy ph01 = Pharmacy(
    id: 'ph01',
    name: 'Apotek Sehat 1',
    address: 'Jl. Danau Tamblingan No. 12, Sanur',
    phone: '+62361000101',
    coordinate: sanur,
    openingHours: OpeningHours(is24h: true),
    region: 'Sanur',
  );

  test('SubstituteService finds same-group OTC brands and blocks prescription substitutes', () async {
    final PharmacyRepository repo = PharmacyRepository(
      dataSource: _FakeDataSource(
        pharmacies: <Pharmacy>[ph01],
        medicines: <Medicine>[
          sanmol,
          biogesic,
          differentStrength,
          amoxsan,
          amoxGenericBrand,
          paracetamolRxLookalike,
        ],
        stocks: <StockEntry>[],
      ),
    );
    await repo.load();
    final SubstituteService service = SubstituteService(repository: repo);

    final List<Medicine> otcSubstitutes = service.findSubstitutes(
      BrandTarget(biogesic),
    );
    expect(otcSubstitutes.map((Medicine m) => m.brand), <String>['Sanmol']);

    expect(service.findSubstitutes(BrandTarget(amoxsan)), isEmpty);
    expect(
      service.findSubstitutes(
        GenericTarget(
          MedicineGroup(
            activeIngredient: 'Paracetamol',
            strength: '500 mg',
            form: 'Tablet',
          ),
        ),
      ),
      isEmpty,
    );
  });

  test('ResultsController handles outside Bali, missing location, error, radius steps, and Scenario C', () async {
    final PharmacyRepository failingRepo = PharmacyRepository(
      dataSource: const _FakeDataSource(
        pharmacies: <Pharmacy>[],
        medicines: <Medicine>[],
        stocks: <StockEntry>[],
        shouldThrow: true,
      ),
    );
    final ResultsController errorController = ResultsController(
      repository: failingRepo,
      searchService: PharmacySearchService(
        repository: failingRepo,
        clock: _FakeClock(demoNight),
      ),
    );
    await errorController.loadResults(target: BrandTarget(biogesic), origin: sanur);
    expect(errorController.state, isA<ResultsError>());

    final PharmacyRepository repo = PharmacyRepository(
      dataSource: _FakeDataSource(
        pharmacies: <Pharmacy>[ph01],
        medicines: <Medicine>[sanmol, biogesic, amoxsan],
        stocks: <StockEntry>[
          StockEntry(
            pharmacyId: 'ph01',
            medicineId: 'md01',
            quantity: 12,
            updatedAt: demoNight.subtract(const Duration(minutes: 15)),
          ),
        ],
      ),
    );
    final ResultsController controller = ResultsController(
      repository: repo,
      searchService: PharmacySearchService(
        repository: repo,
        clock: _FakeClock(demoNight),
      ),
    );

    await controller.loadResults(target: BrandTarget(biogesic), origin: null);
    expect(controller.state, isA<ResultsLocationNeeded>());

    await controller.loadResults(target: BrandTarget(biogesic), origin: jakarta);
    expect(controller.state, isA<ResultsOutsideCoverage>());

    // Scenario C: Biogesic empty -> offers 10 km step and Sanmol substitute -> selecting Sanmol finds ph01.
    await controller.loadResults(target: BrandTarget(biogesic), origin: sanur);
    expect(controller.state, isA<ResultsEmpty>());
    final ResultsEmpty empty5 = controller.state as ResultsEmpty;
    expect(empty5.nextRadiusKm, 10);
    expect(empty5.canHaveSubstitute, isTrue);
    expect(empty5.substitutes.map((Medicine m) => m.brand), <String>['Sanmol']);

    controller.expandToNextRadius();
    expect((controller.state as ResultsEmpty).radiusKm, 10);
    expect((controller.state as ResultsEmpty).nextRadiusKm, 20);

    controller.expandToNextRadius();
    expect((controller.state as ResultsEmpty).radiusKm, 20);
    expect((controller.state as ResultsEmpty).nextRadiusKm, 50);

    controller.expandToNextRadius();
    expect((controller.state as ResultsEmpty).radiusKm, 50);
    expect((controller.state as ResultsEmpty).nextRadiusKm, isNull);

    controller.selectSubstitute(sanmol);
    expect(controller.state, isA<ResultsData>());
    expect(
      (controller.state as ResultsData).results.single.pharmacy.name,
      'Apotek Sehat 1',
    );
  });
}
