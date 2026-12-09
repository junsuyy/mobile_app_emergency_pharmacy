import 'dart:io';

import 'package:apotek_darurat/data/json_asset_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_repository.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/domain/medicine.dart';
import 'package:apotek_darurat/domain/opening_hours.dart';
import 'package:apotek_darurat/domain/pharmacy.dart';
import 'package:apotek_darurat/domain/stock_entry.dart';
import 'package:apotek_darurat/services/app_clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedClock implements AppClock {
  _FixedClock(this.fixedNow);

  final DateTime fixedNow;

  @override
  DateTime now() => fixedNow;
}

class _FakeDataSource implements PharmacyDataSource {
  int pharmacyCalls = 0;
  int medicineCalls = 0;
  int stockCalls = 0;

  @override
  Future<List<Pharmacy>> loadPharmacies() async {
    pharmacyCalls++;
    return <Pharmacy>[
      Pharmacy(
        id: 'ph_fake',
        name: 'Apotek Palsu',
        address: 'Jl. Uji No. 1',
        phone: '+62361000000',
        coordinate: Coordinate(lat: -8.67, lng: 115.26),
        openingHours: OpeningHours(is24h: true),
        region: 'Denpasar',
      ),
    ];
  }

  @override
  Future<List<Medicine>> loadMedicines() async {
    medicineCalls++;
    return <Medicine>[
      OverTheCounterMedicine(
        id: 'md_fake',
        brand: 'Sanmol',
        activeIngredient: 'Paracetamol',
        strength: '500 mg',
        form: 'Tablet',
      ),
    ];
  }

  @override
  Future<List<StockEntry>> loadStock() async {
    stockCalls++;
    return <StockEntry>[
      StockEntry(
        pharmacyId: 'ph_fake',
        medicineId: 'md_fake',
        quantity: 7,
        updatedAt: DateTime(2026, 12, 9, 0, 0),
      ),
    ];
  }
}

class _StubAssetBundle extends CachingAssetBundle {
  _StubAssetBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    throw FlutterError('Asset not loaded as bytes: $key');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final String? content = files[key];
    if (content == null) {
      throw FlutterError('Unable to load asset: "$key".');
    }
    return content;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JsonAssetDataSource and AppClock', () {
    test('loads JSON assets into domain objects and computes updatedAt from AppClock', () async {
      final DateTime fixedNow = DateTime(2026, 12, 9, 1, 0);
      final AppClock clock = _FixedClock(fixedNow);
      final JsonAssetDataSource dataSource = JsonAssetDataSource(now: clock.now);

      final List<Pharmacy> pharmacies = await dataSource.loadPharmacies();
      final List<Medicine> medicines = await dataSource.loadMedicines();
      final List<StockEntry> stocks = await dataSource.loadStock();

      expect(pharmacies, hasLength(36));
      expect(medicines, hasLength(15));
      expect(stocks, hasLength(205));
      expect(medicines.whereType<OverTheCounterMedicine>(), hasLength(12));
      expect(medicines.whereType<PrescriptionMedicine>(), hasLength(3));

      final StockEntry firstStock = stocks.first;
      expect(
        firstStock.updatedAt,
        fixedNow.subtract(const Duration(minutes: 15)),
      );
      final StockEntry staleStock = stocks.firstWhere((StockEntry s) => s.pharmacyId == 'ph02' && s.medicineId == 'md01');
      expect(staleStock.isStale(fixedNow), isTrue);

      stdout.writeln(
        'Data termuat: ${pharmacies.length} apotek, ${medicines.length} obat, ${stocks.length} stok.',
      );
    });

    test('SystemClock returns current system time', () {
      final DateTime before = DateTime.now();
      final DateTime current = SystemClock().now();
      final DateTime after = DateTime.now();

      expect(current.isBefore(before), isFalse);
      expect(current.isAfter(after), isFalse);
    });

    test('SimulatedClock overrides hour/minute cleanly and resets to system time', () {
      final SimulatedClock clock = SimulatedClock();
      expect(clock.isSimulated, isFalse);

      final DateTime noon = DateTime(2026, 5, 1, 12, 0);
      clock.setHourMinute(1, 0, relativeTo: noon);
      expect(clock.isSimulated, isTrue);
      expect(clock.now(), DateTime(2026, 5, 2, 1, 0));

      clock.setTime(DateTime(2026, 5, 1, 1, 0));
      expect(clock.now(), DateTime(2026, 5, 1, 1, 0));

      clock.useSystemTime();
      expect(clock.isSimulated, isFalse);
    });

    test('throws catchable DataLoadException on missing or corrupt JSON', () async {
      final _StubAssetBundle brokenBundle = _StubAssetBundle(<String, String>{
        'assets/data/medicines.json': '{not-valid-json',
        'assets/data/stock.json': '[{"pharmacyId":"ph01","medicineId":"md01","quantity":-3,"updatedMinutesAgo":5}]',
      });
      final JsonAssetDataSource dataSource = JsonAssetDataSource(bundle: brokenBundle);

      await expectLater(dataSource.loadPharmacies(), throwsA(isA<DataLoadException>()));
      await expectLater(dataSource.loadMedicines(), throwsA(isA<DataLoadException>()));
      await expectLater(dataSource.loadStock(), throwsA(isA<DataLoadException>()));
    });
  });

  group('PharmacyRepository', () {
    test('loads once via PharmacyDataSource and caches in memory', () async {
      final _FakeDataSource fakeSource = _FakeDataSource();
      final PharmacyRepository repository = PharmacyRepository(dataSource: fakeSource);

      expect(() => repository.pharmacies, throwsStateError);

      await Future.wait<void>(<Future<void>>[
        repository.load(),
        repository.load(),
      ]);
      await repository.load();

      expect(repository.isLoaded, isTrue);
      expect(fakeSource.pharmacyCalls, 1);
      expect(fakeSource.medicineCalls, 1);
      expect(fakeSource.stockCalls, 1);

      expect(repository.pharmacyById('ph_fake')?.name, 'Apotek Palsu');
      expect(repository.pharmacyById('missing'), isNull);
      expect(repository.stockForMedicine('md_fake'), hasLength(1));

      stdout.writeln(
        'Uji fake data: ${repository.pharmacies.length} apotek, ${repository.medicines.length} obat, ${repository.stocks.length} stok.',
      );
    });
  });

  test('data and services layers do not import Flutter UI widgets', () {
    for (final String dirPath in <String>['lib/data', 'lib/services']) {
      final List<File> files = Directory(dirPath)
          .listSync(recursive: true)
          .whereType<File>()
          .where((File f) => f.path.endsWith('.dart'))
          .toList();
      for (final File file in files) {
        final String content = file.readAsStringSync();
        expect(content.contains('package:material_ui/'), isFalse);
        expect(content.contains('package:flutter/material.dart'), isFalse);
        expect(content.contains('package:flutter/widgets.dart'), isFalse);
        if (!file.path.endsWith('json_asset_data_source.dart')) {
          expect(content.contains('package:flutter/'), isFalse);
        }
      }
    }
  });
}
