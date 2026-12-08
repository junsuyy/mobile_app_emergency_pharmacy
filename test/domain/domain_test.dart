import 'dart:io';

import 'package:apotek_darurat/core/app_rules.dart';
import 'package:apotek_darurat/domain/area.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/domain/medicine.dart';
import 'package:apotek_darurat/domain/medicine_group.dart';
import 'package:apotek_darurat/domain/opening_hours.dart';
import 'package:apotek_darurat/domain/pharmacy.dart';
import 'package:apotek_darurat/domain/search_result.dart';
import 'package:apotek_darurat/domain/search_target.dart';
import 'package:apotek_darurat/domain/stock_entry.dart';
import 'package:apotek_darurat/domain/stock_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OpeningHours', () {
    test('handles daytime, 24h, and midnight-crossing schedules', () {
      final OpeningHours daytime = OpeningHours(
        is24h: false,
        open: '08:00',
        close: '22:00',
      );
      expect(daytime.isOpenAt(DateTime(2026, 12, 9, 8, 0)), isTrue);
      expect(daytime.isOpenAt(DateTime(2026, 12, 9, 21, 59)), isTrue);
      expect(daytime.isOpenAt(DateTime(2026, 12, 9, 22, 0)), isFalse);
      expect(daytime.isOpenAt(DateTime(2026, 12, 9, 7, 59)), isFalse);
      expect(daytime.closingLabel(), 'Buka sampai 22.00');

      final OpeningHours alwaysOpen = OpeningHours(is24h: true);
      expect(alwaysOpen.isOpenAt(DateTime(2026, 12, 9, 3, 0)), isTrue);
      expect(alwaysOpen.closingLabel(), 'Buka 24 jam');

      final OpeningHours overnight = OpeningHours(
        is24h: false,
        open: '18:00',
        close: '02:00',
      );
      expect(overnight.isOpenAt(DateTime(2026, 12, 9, 18, 0)), isTrue);
      expect(overnight.isOpenAt(DateTime(2026, 12, 9, 23, 30)), isTrue);
      expect(overnight.isOpenAt(DateTime(2026, 12, 9, 1, 0)), isTrue);
      expect(overnight.isOpenAt(DateTime(2026, 12, 9, 2, 0)), isFalse);
      expect(overnight.isOpenAt(DateTime(2026, 12, 9, 12, 0)), isFalse);
      expect(overnight.closingLabel(), 'Buka sampai 02.00');
    });
  });

  group('StockStatus and StockEntry', () {
    test('maps quantity boundaries 0, 1..5, and 6+ and rejects negative', () {
      expect(StockStatus.fromQuantity(0), StockStatus.habis);
      expect(StockStatus.fromQuantity(1), StockStatus.terbatas);
      expect(StockStatus.fromQuantity(5), StockStatus.terbatas);
      expect(StockStatus.fromQuantity(6), StockStatus.tersedia);
      expect(() => StockStatus.fromQuantity(-1), throwsArgumentError);
    });

    test('detects stale stock strictly after 24 hours and rejects negative', () {
      final DateTime now = DateTime(2026, 12, 9, 12, 0);
      final StockEntry fresh = StockEntry(
        pharmacyId: 'ph01',
        medicineId: 'md01',
        quantity: 3,
        updatedAt: now.subtract(const Duration(hours: 23, minutes: 59)),
      );
      final StockEntry boundary = StockEntry(
        pharmacyId: 'ph01',
        medicineId: 'md01',
        quantity: 3,
        updatedAt: now.subtract(const Duration(hours: 24)),
      );
      final StockEntry stale = StockEntry(
        pharmacyId: 'ph01',
        medicineId: 'md01',
        quantity: 3,
        updatedAt: now.subtract(const Duration(hours: 24, minutes: 1)),
      );

      expect(fresh.status, StockStatus.terbatas);
      expect(fresh.isStale(now), isFalse);
      expect(boundary.isStale(now), isFalse);
      expect(stale.isStale(now), isTrue);

      expect(
        () => StockEntry(
          pharmacyId: 'ph01',
          medicineId: 'md01',
          quantity: -1,
          updatedAt: now,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Coordinate and Bali bounds', () {
    test('calculates Haversine distance from (0,0) to (0,1) around 111.2 km', () {
      final Coordinate origin = Coordinate(lat: 0, lng: 0);
      final Coordinate eastOneDeg = Coordinate(lat: 0, lng: 1);
      expect(origin.distanceKmTo(eastOneDeg), closeTo(111.2, 0.5));
    });

    test('rejects out-of-range coordinates', () {
      expect(() => Coordinate(lat: -91, lng: 115), throwsRangeError);
      expect(() => Coordinate(lat: -8, lng: 181), throwsRangeError);
    });

    test('checks Bali bounding box and 14 manual areas', () {
      expect(Area.baliAreas, hasLength(14));
      final Area sanur = Area.baliAreas.firstWhere((Area a) => a.name == 'Sanur');
      expect(AppRules.isWithinBali(sanur.coordinate.lat, sanur.coordinate.lng), isTrue);
      expect(AppRules.isWithinBali(-7.2575, 112.7521), isFalse);
    });
  });

  group('Medicine polymorphism and SearchTarget', () {
    test('distinguishes OTC vs prescription substitute rules and matching', () {
      final OverTheCounterMedicine sanmol = OverTheCounterMedicine(
        id: 'md01',
        brand: 'Sanmol',
        activeIngredient: 'Paracetamol',
        strength: '500 mg',
        form: 'Tablet',
        isPopular: true,
      );
      final OverTheCounterMedicine panadol = OverTheCounterMedicine(
        id: 'md02',
        brand: 'Panadol',
        activeIngredient: 'Paracetamol',
        strength: '500 mg',
        form: 'Tablet',
      );
      final PrescriptionMedicine amox = PrescriptionMedicine(
        id: 'md03',
        brand: 'Amoxsan',
        activeIngredient: 'Amoxicillin',
        strength: '500 mg',
        form: 'Kapsul',
      );

      expect(sanmol.canHaveSubstitute, isTrue);
      expect(sanmol.warningText, isNull);
      expect(amox.canHaveSubstitute, isFalse);
      expect(amox.warningText, isNotNull);

      final GenericTarget paracetamolGroup = GenericTarget(
        MedicineGroup(
          activeIngredient: 'paracetamol',
          strength: '500 mg',
          form: 'tablet',
        ),
      );
      expect(paracetamolGroup.matches(sanmol), isTrue);
      expect(paracetamolGroup.matches(panadol), isTrue);
      expect(paracetamolGroup.matches(amox), isFalse);

      final BrandTarget brandOnly = BrandTarget(sanmol);
      expect(brandOnly.matches(sanmol), isTrue);
      expect(brandOnly.matches(panadol), isFalse);
    });

    test('composes Pharmacy and SearchResult cleanly', () {
      final Pharmacy pharmacy = Pharmacy(
        id: 'ph01',
        name: 'Apotek Sehat 1',
        address: 'Jl. Danau Tamblingan No. 1, Sanur',
        phone: '+62361000001',
        coordinate: Coordinate(lat: -8.6750, lng: 115.2611),
        openingHours: OpeningHours(is24h: true),
        region: 'Denpasar',
      );
      final OverTheCounterMedicine medicine = OverTheCounterMedicine(
        id: 'md01',
        brand: 'Sanmol',
        activeIngredient: 'Paracetamol',
        strength: '500 mg',
        form: 'Tablet',
      );
      final StockEntry stock = StockEntry(
        pharmacyId: pharmacy.id,
        medicineId: medicine.id,
        quantity: 10,
        updatedAt: DateTime(2026, 12, 9, 11, 0),
      );
      final SearchResult result = SearchResult(
        pharmacy: pharmacy,
        medicine: medicine,
        stockEntry: stock,
        distanceKm: 0.8,
        isOpen: true,
      );

      expect(result.isOpen, isTrue);
      expect(result.stockEntry.status, StockStatus.tersedia);
    });
  });

  test('lib/domain does not import Flutter packages', () {
    final Directory domainDir = Directory('lib/domain');
    expect(domainDir.existsSync(), isTrue);

    final List<File> dartFiles = domainDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) => f.path.endsWith('.dart'))
        .toList();
    expect(dartFiles, isNotEmpty);

    for (final File file in dartFiles) {
      final String content = file.readAsStringSync();
      expect(
        content.contains('package:flutter/'),
        isFalse,
        reason: '${file.path} must not import Flutter.',
      );
      expect(
        content.contains('package:material_ui/'),
        isFalse,
        reason: '${file.path} must not import material_ui.',
      );
    }
  });
}
