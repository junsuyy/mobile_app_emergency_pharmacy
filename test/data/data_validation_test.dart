import 'package:apotek_darurat/core/app_rules.dart';
import 'package:apotek_darurat/data/json_asset_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_repository.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/domain/medicine.dart';
import 'package:apotek_darurat/domain/medicine_group.dart';
import 'package:apotek_darurat/domain/pharmacy.dart';
import 'package:apotek_darurat/domain/search_result.dart';
import 'package:apotek_darurat/domain/search_target.dart';
import 'package:apotek_darurat/domain/stock_entry.dart';
import 'package:apotek_darurat/domain/stock_status.dart';
import 'package:apotek_darurat/services/app_clock.dart';
import 'package:apotek_darurat/services/pharmacy_search_service.dart';
import 'package:apotek_darurat/services/substitute_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedClock implements AppClock {
  const _FixedClock(this.fixedNow);

  final DateTime fixedNow;

  @override
  DateTime now() => fixedNow;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const List<String> expectedRegions = <String>[
    'Denpasar',
    'Badung',
    'Gianyar',
    'Tabanan',
    'Klungkung',
    'Bangli',
    'Karangasem',
    'Buleleng',
    'Jembrana',
  ];

  test('validates full D1-D3 dataset structure and Scenarios A, B, C at 01:00', () async {
    final DateTime demoNight = DateTime(2026, 5, 1, 1, 0);
    final PharmacyRepository repository = PharmacyRepository(
      dataSource: JsonAssetDataSource(now: () => demoNight),
    );
    await repository.load();

    final List<Pharmacy> pharmacies = repository.pharmacies;
    final List<Medicine> medicines = repository.medicines;
    final List<StockEntry> stocks = repository.stocks;

    // D1 checks: 36 pharmacies, 4 per region across 9 regions, all within Bali.
    expect(pharmacies, hasLength(36));
    for (final String region in expectedRegions) {
      expect(
        pharmacies.where((Pharmacy p) => p.region == region),
        hasLength(4),
        reason: 'Region $region must have exactly 4 pharmacies.',
      );
    }
    for (final Pharmacy pharmacy in pharmacies) {
      expect(
        AppRules.isWithinBali(
          pharmacy.coordinate.lat,
          pharmacy.coordinate.lng,
        ),
        isTrue,
      );
    }

    // D2 checks: 14-16 medicines, 8 popular OTC, >=2 prescription, >=1 group with 3 brands.
    expect(medicines.length, inInclusiveRange(14, 16));
    final List<Medicine> popular = medicines
        .where((Medicine m) => m.isPopular)
        .toList(growable: false);
    expect(popular, hasLength(8));
    expect(popular.every((Medicine m) => m is OverTheCounterMedicine), isTrue);
    expect(
      medicines.whereType<PrescriptionMedicine>().length,
      greaterThanOrEqualTo(2),
    );
    final Map<MedicineGroup, int> groupSizes = <MedicineGroup, int>{};
    for (final Medicine m in medicines) {
      groupSizes[m.group] = (groupSizes[m.group] ?? 0) + 1;
    }
    expect(groupSizes.values.any((int count) => count >= 3), isTrue);

    // D3 referential integrity & value edge checks.
    final Set<String> pharmacyIds = pharmacies.map((Pharmacy p) => p.id).toSet();
    final Set<String> medicineIds = medicines.map((Medicine m) => m.id).toSet();
    for (final StockEntry stock in stocks) {
      expect(pharmacyIds, contains(stock.pharmacyId));
      expect(medicineIds, contains(stock.medicineId));
      expect(stock.quantity, greaterThanOrEqualTo(0));
    }
    expect(
      pharmacies.any((Pharmacy p) => !p.openingHours.isOpenAt(demoNight)),
      isTrue,
    );
    expect(
      stocks.any((StockEntry s) => s.status == StockStatus.terbatas),
      isTrue,
    );
    expect(stocks.any((StockEntry s) => s.isStale(demoNight)), isTrue);

    final PharmacySearchService searchService = PharmacySearchService(
      repository: repository,
      clock: _FixedClock(demoNight),
    );
    final SubstituteService substituteService = SubstituteService(
      repository: repository,
    );

    final Coordinate sanur = Coordinate(lat: -8.6750, lng: 115.2611);
    final Medicine sanmol = medicines.firstWhere((Medicine m) => m.brand == 'Sanmol');
    final Medicine panadol = medicines.firstWhere((Medicine m) => m.brand == 'Panadol');
    final Medicine biogesic = medicines.firstWhere((Medicine m) => m.brand == 'Biogesic');

    // Scenario A (Sanur, 01:00): Paracetamol available at nearest open 24h pharmacy.
    final List<SearchResult> scenarioA = searchService.search(
      target: GenericTarget(sanmol.group),
      origin: sanur,
      radiusKm: 5,
      openNowOnly: true,
    );
    expect(scenarioA, isNotEmpty);
    expect(scenarioA.first.pharmacy.id, 'ph01');
    expect(scenarioA.first.pharmacy.openingHours.is24h, isTrue);
    expect(scenarioA.first.stockEntry.status, StockStatus.tersedia);

    // Scenario A across all 9 regions at 01:00: each region has an open Tersedia Paracetamol.
    for (final String region in expectedRegions) {
      final Pharmacy regionAnchor = pharmacies.firstWhere(
        (Pharmacy p) => p.region == region && p.openingHours.isOpenAt(demoNight),
      );
      final List<SearchResult> regional = searchService.search(
        target: GenericTarget(sanmol.group),
        origin: regionAnchor.coordinate,
        radiusKm: 5,
        openNowOnly: true,
      );
      expect(
        regional.any((SearchResult r) => r.stockEntry.status == StockStatus.tersedia),
        isTrue,
        reason: 'Region $region must have Paracetamol Tersedia open at 01:00.',
      );
    }

    // Scenario B (Sanur, 01:00): Panadol 0 at ph01, skips ph01 and returns ph03.
    final List<SearchResult> scenarioB = searchService.search(
      target: BrandTarget(panadol),
      origin: sanur,
      radiusKm: 5,
      openNowOnly: true,
    );
    expect(scenarioB, isNotEmpty);
    expect(scenarioB.any((SearchResult r) => r.pharmacy.id == 'ph01'), isFalse);
    expect(scenarioB.first.pharmacy.id, 'ph03');

    // Scenario C (Sanur, 01:00): Biogesic empty within 5 km, same-group substitutes available.
    final List<SearchResult> scenarioC = searchService.search(
      target: BrandTarget(biogesic),
      origin: sanur,
      radiusKm: 5,
      openNowOnly: true,
    );
    expect(scenarioC, isEmpty);

    final List<Medicine> substitutes = substituteService.findSubstitutes(
      BrandTarget(biogesic),
    );
    final List<Medicine> availableSubstitutes = substitutes
        .where(
          (Medicine candidate) => searchService
              .search(
                target: BrandTarget(candidate),
                origin: sanur,
                radiusKm: 5,
                openNowOnly: true,
              )
              .isNotEmpty,
        )
        .toList(growable: false);
    expect(
      availableSubstitutes.map((Medicine m) => m.brand),
      containsAll(<String>['Sanmol', 'Panadol']),
    );
  });
}
