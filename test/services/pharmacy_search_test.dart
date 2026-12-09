import 'package:apotek_darurat/controllers/results_controller.dart';
import 'package:apotek_darurat/controllers/results_state.dart';
import 'package:apotek_darurat/data/pharmacy_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_repository.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/domain/medicine.dart';
import 'package:apotek_darurat/domain/medicine_group.dart';
import 'package:apotek_darurat/domain/opening_hours.dart';
import 'package:apotek_darurat/domain/pharmacy.dart';
import 'package:apotek_darurat/domain/search_result.dart';
import 'package:apotek_darurat/domain/search_target.dart';
import 'package:apotek_darurat/domain/stock_entry.dart';
import 'package:apotek_darurat/domain/stock_status.dart';
import 'package:apotek_darurat/services/app_clock.dart';
import 'package:apotek_darurat/services/pharmacy_search_service.dart';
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
  });

  final List<Pharmacy> pharmacies;
  final List<Medicine> medicines;
  final List<StockEntry> stocks;

  @override
  Future<List<Pharmacy>> loadPharmacies() async => pharmacies;

  @override
  Future<List<Medicine>> loadMedicines() async => medicines;

  @override
  Future<List<StockEntry>> loadStock() async => stocks;
}

void main() {
  final DateTime demoNight = DateTime(2026, 5, 1, 1, 0);
  final Coordinate sanur = Coordinate(lat: -8.6750, lng: 115.2611);
  final Coordinate denpasar = Coordinate(lat: -8.6680, lng: 115.2060);
  final Coordinate badung = Coordinate(lat: -8.6913, lng: 115.1682);

  final MedicineGroup paracetamolGroup = MedicineGroup(
    activeIngredient: 'Paracetamol',
    strength: '500 mg',
    form: 'Tablet',
  );
  final OverTheCounterMedicine sanmol = OverTheCounterMedicine(
    id: 'md01',
    brand: 'Sanmol',
    activeIngredient: 'Paracetamol',
    strength: '500 mg',
    form: 'Tablet',
  );
  final OverTheCounterMedicine panadol = OverTheCounterMedicine(
    id: 'md02',
    brand: 'Panadol',
    activeIngredient: 'Paracetamol',
    strength: '500 mg',
    form: 'Tablet',
  );

  final List<Pharmacy> demoPharmacies = <Pharmacy>[
    Pharmacy(
      id: 'ph01',
      name: 'Apotek Sehat 1',
      address: 'Jl. Danau Tamblingan, Sanur',
      phone: '0361-111111',
      coordinate: sanur,
      openingHours: OpeningHours(is24h: true),
      region: 'Sanur',
    ),
    Pharmacy(
      id: 'ph02',
      name: 'Apotek Sehat 2',
      address: 'Jl. Teuku Umar, Denpasar',
      phone: '0361-222222',
      coordinate: denpasar,
      openingHours: OpeningHours(is24h: false, open: '08:00', close: '22:00'),
      region: 'Denpasar',
    ),
    Pharmacy(
      id: 'ph03',
      name: 'Apotek Sehat 3',
      address: 'Jl. Raya Kuta, Badung',
      phone: '0361-333333',
      coordinate: badung,
      openingHours: OpeningHours(is24h: false, open: '18:00', close: '02:00'),
      region: 'Badung',
    ),
  ];

  final List<StockEntry> demoStocks = <StockEntry>[
    StockEntry(
      pharmacyId: 'ph01',
      medicineId: 'md01',
      quantity: 12,
      updatedAt: demoNight.subtract(const Duration(minutes: 20)),
    ),
    StockEntry(
      pharmacyId: 'ph01',
      medicineId: 'md02',
      quantity: 0,
      updatedAt: demoNight.subtract(const Duration(minutes: 20)),
    ),
    StockEntry(
      pharmacyId: 'ph02',
      medicineId: 'md01',
      quantity: 3,
      updatedAt: demoNight.subtract(const Duration(hours: 25)),
    ),
    StockEntry(
      pharmacyId: 'ph03',
      medicineId: 'md02',
      quantity: 10,
      updatedAt: demoNight.subtract(const Duration(minutes: 10)),
    ),
  ];

  test('filters zero stock, enforces radius and open-now toggle for scenarios A and B', () async {
    final PharmacyRepository repo = PharmacyRepository(
      dataSource: _FakeDataSource(
        pharmacies: demoPharmacies,
        medicines: <Medicine>[sanmol, panadol],
        stocks: demoStocks,
      ),
    );
    await repo.load();

    final PharmacySearchService service = PharmacySearchService(
      repository: repo,
      clock: _FakeClock(demoNight),
    );

    // Scenario A: Paracetamol generic at 01:00 in Sanur within 5 km -> ph01 open.
    final List<SearchResult> scenarioA = service.search(
      target: GenericTarget(paracetamolGroup),
      origin: sanur,
      radiusKm: 5,
      openNowOnly: true,
    );
    expect(scenarioA.map((SearchResult r) => r.pharmacy.id), <String>['ph01']);
    expect(scenarioA.single.stockEntry.status, StockStatus.tersedia);

    // Closed ph02 (~6.1 km) excluded when openNowOnly is true, included when false.
    final List<SearchResult> openOnlyAt10Km = service.search(
      target: GenericTarget(paracetamolGroup),
      origin: sanur,
      radiusKm: 10,
      openNowOnly: true,
    );
    expect(openOnlyAt10Km.map((SearchResult r) => r.pharmacy.id), <String>['ph01']);

    final List<SearchResult> withClosedAt10Km = service.search(
      target: GenericTarget(paracetamolGroup),
      origin: sanur,
      radiusKm: 10,
      openNowOnly: false,
    );
    expect(
      withClosedAt10Km.map((SearchResult r) => r.pharmacy.id),
      <String>['ph01', 'ph02'],
    );
    expect(withClosedAt10Km.last.isOpen, isFalse);

    // Scenario B: BrandTarget Panadol skips ph01 (qty 0) and finds ph03 at 20 km.
    final List<SearchResult> scenarioB = service.search(
      target: BrandTarget(panadol),
      origin: sanur,
      radiusKm: 20,
      openNowOnly: true,
    );
    expect(scenarioB.map((SearchResult r) => r.pharmacy.id), <String>['ph03']);
    expect(scenarioB.single.isOpen, isTrue);
  });

  test('ranks results by ascending distance and tie-breaks by pharmacy name', () async {
    final Coordinate equalDistanceCoord = Coordinate(lat: -8.6800, lng: 115.2611);
    final Coordinate fartherCoord = Coordinate(lat: -8.6900, lng: 115.2611);
    final PharmacyRepository repo = PharmacyRepository(
      dataSource: _FakeDataSource(
        pharmacies: <Pharmacy>[
          Pharmacy(
            id: 'b',
            name: 'Apotek Beta',
            address: 'Jl. Beta',
            phone: '0361-100',
            coordinate: equalDistanceCoord,
            openingHours: OpeningHours(is24h: true),
            region: 'Sanur',
          ),
          Pharmacy(
            id: 'c',
            name: 'Apotek Alpha Far',
            address: 'Jl. Far',
            phone: '0361-200',
            coordinate: fartherCoord,
            openingHours: OpeningHours(is24h: true),
            region: 'Sanur',
          ),
          Pharmacy(
            id: 'a',
            name: 'Apotek Alpha',
            address: 'Jl. Alpha',
            phone: '0361-300',
            coordinate: equalDistanceCoord,
            openingHours: OpeningHours(is24h: true),
            region: 'Sanur',
          ),
        ],
        medicines: <Medicine>[sanmol],
        stocks: <StockEntry>[
          StockEntry(pharmacyId: 'b', medicineId: 'md01', quantity: 5, updatedAt: demoNight),
          StockEntry(pharmacyId: 'c', medicineId: 'md01', quantity: 9, updatedAt: demoNight),
          StockEntry(pharmacyId: 'a', medicineId: 'md01', quantity: 7, updatedAt: demoNight),
        ],
      ),
    );
    await repo.load();

    final PharmacySearchService service = PharmacySearchService(
      repository: repo,
      clock: _FakeClock(demoNight),
    );
    final List<SearchResult> ranked = service.search(
      target: GenericTarget(paracetamolGroup),
      origin: sanur,
      radiusKm: 10,
      openNowOnly: true,
    );

    expect(
      ranked.map((SearchResult r) => r.pharmacy.name).toList(),
      <String>['Apotek Alpha', 'Apotek Beta', 'Apotek Alpha Far'],
    );
  });

  test('ResultsController toggles openNowOnly and radiusKm across Data and Empty states', () async {
    final PharmacyRepository repo = PharmacyRepository(
      dataSource: _FakeDataSource(
        pharmacies: demoPharmacies,
        medicines: <Medicine>[sanmol, panadol],
        stocks: demoStocks,
      ),
    );
    final ResultsController controller = ResultsController(
      repository: repo,
      searchService: PharmacySearchService(
        repository: repo,
        clock: _FakeClock(demoNight),
      ),
    );

    expect(controller.openNowOnly, isTrue);
    expect(controller.radiusKm, 5);
    expect(controller.state, isA<ResultsLoading>());

    // Brand Panadol at 5 km -> empty because ph01 qty 0 and ph03 is ~10.4 km away.
    await controller.loadResults(
      target: BrandTarget(panadol),
      origin: sanur,
    );
    expect(controller.state, isA<ResultsEmpty>());

    controller.setRadiusKm(20);
    expect(controller.state, isA<ResultsData>());
    final ResultsData data = controller.state as ResultsData;
    expect(data.results.single.pharmacy.name, 'Apotek Sehat 3');
  });
}
