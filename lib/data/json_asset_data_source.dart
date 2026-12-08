import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../domain/coordinate.dart';
import '../domain/medicine.dart';
import '../domain/opening_hours.dart';
import '../domain/pharmacy.dart';
import '../domain/stock_entry.dart';
import 'pharmacy_data_source.dart';

/// Polymorphism: implements PharmacyDataSource by decoding local JSON asset files.
class JsonAssetDataSource implements PharmacyDataSource {
  JsonAssetDataSource({
    DateTime Function()? now,
    AssetBundle? bundle,
    this.pharmaciesPath = 'assets/data/pharmacies.json',
    this.medicinesPath = 'assets/data/medicines.json',
    this.stockPath = 'assets/data/stock.json',
  }) : _now = now ?? DateTime.now,
       _bundle = bundle ?? rootBundle;

  final DateTime Function() _now;
  final AssetBundle _bundle;
  final String pharmaciesPath;
  final String medicinesPath;
  final String stockPath;

  @override
  Future<List<Pharmacy>> loadPharmacies() {
    return _parseAssetList<Pharmacy>(pharmaciesPath, _parsePharmacy);
  }

  @override
  Future<List<Medicine>> loadMedicines() {
    return _parseAssetList<Medicine>(medicinesPath, _parseMedicine);
  }

  @override
  Future<List<StockEntry>> loadStock() {
    final DateTime snapshotTime = _now();
    return _parseAssetList<StockEntry>(
      stockPath,
      (Map<String, dynamic> row) => _parseStock(row, snapshotTime),
    );
  }

  Future<List<T>> _parseAssetList<T>(
    String path,
    T Function(Map<String, dynamic> row) parseItem,
  ) async {
    final String raw;
    try {
      raw = await _bundle.loadString(path);
    } catch (error) {
      throw DataLoadException('Gagal membaca berkas data: $path', error);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (error) {
      throw DataLoadException('Format JSON rusak pada berkas: $path', error);
    }

    if (decoded is! List<dynamic>) {
      throw DataLoadException('Struktur JSON harus berupa daftar pada berkas: $path');
    }

    try {
      return decoded.map((dynamic entry) {
        if (entry is! Map<String, dynamic>) {
          throw FormatException('Elemen JSON bukan objek pada $path');
        }
        return parseItem(entry);
      }).toList(growable: false);
    } catch (error) {
      if (error is DataLoadException) {
        rethrow;
      }
      throw DataLoadException('Data tidak valid pada berkas: $path', error);
    }
  }

  Pharmacy _parsePharmacy(Map<String, dynamic> row) {
    final Object? hoursRaw = row['hours'];
    if (hoursRaw is! Map<String, dynamic>) {
      throw const FormatException('Field hours harus berupa objek.');
    }
    return Pharmacy(
      id: _requireString(row, 'id'),
      name: _requireString(row, 'name'),
      address: _requireString(row, 'address'),
      phone: _requireString(row, 'phone'),
      coordinate: Coordinate(
        lat: _requireNum(row, 'lat').toDouble(),
        lng: _requireNum(row, 'lng').toDouble(),
      ),
      openingHours: OpeningHours(
        is24h: _requireBool(hoursRaw, 'is24h'),
        open: hoursRaw['open'] as String?,
        close: hoursRaw['close'] as String?,
      ),
      region: _requireString(row, 'region'),
      isSynthetic: (row['isSynthetic'] as bool?) ?? false,
    );
  }

  Medicine _parseMedicine(Map<String, dynamic> row) {
    final String category = _requireString(row, 'category').toLowerCase();
    final Object? aliasesRaw = row['aliases'];
    final List<String> aliases = aliasesRaw is List<dynamic>
        ? aliasesRaw.map((dynamic item) => item as String).toList()
        : const <String>[];

    final String id = _requireString(row, 'id');
    final String brand = _requireString(row, 'brand');
    final String activeIngredient = _requireString(row, 'activeIngredient');
    final String strength = _requireString(row, 'strength');
    final String form = _requireString(row, 'form');
    final bool isPopular = (row['isPopular'] as bool?) ?? false;

    return switch (category) {
      'bebas' => OverTheCounterMedicine(
        id: id,
        brand: brand,
        activeIngredient: activeIngredient,
        strength: strength,
        form: form,
        aliases: aliases,
        isPopular: isPopular,
      ),
      'resep' => PrescriptionMedicine(
        id: id,
        brand: brand,
        activeIngredient: activeIngredient,
        strength: strength,
        form: form,
        aliases: aliases,
        isPopular: isPopular,
      ),
      _ => throw DataLoadException('Kategori obat tidak dikenal: $category'),
    };
  }

  StockEntry _parseStock(Map<String, dynamic> row, DateTime snapshotTime) {
    final int minutesAgo = _requireInt(row, 'updatedMinutesAgo');
    if (minutesAgo < 0) {
      throw RangeError.value(minutesAgo, 'updatedMinutesAgo', 'Must not be negative.');
    }
    return StockEntry(
      pharmacyId: _requireString(row, 'pharmacyId'),
      medicineId: _requireString(row, 'medicineId'),
      quantity: _requireInt(row, 'quantity'),
      updatedAt: snapshotTime.subtract(Duration(minutes: minutesAgo)),
    );
  }

  String _requireString(Map<String, dynamic> row, String key) {
    final Object? value = row[key];
    if (value is! String) {
      throw FormatException('Field $key harus berupa teks.');
    }
    return value;
  }

  num _requireNum(Map<String, dynamic> row, String key) {
    final Object? value = row[key];
    if (value is! num) {
      throw FormatException('Field $key harus berupa angka.');
    }
    return value;
  }

  int _requireInt(Map<String, dynamic> row, String key) {
    final Object? value = row[key];
    if (value is! int) {
      throw FormatException('Field $key harus berupa bilangan bulat.');
    }
    return value;
  }

  bool _requireBool(Map<String, dynamic> row, String key) {
    final Object? value = row[key];
    if (value is! bool) {
      throw FormatException('Field $key harus berupa boolean.');
    }
    return value;
  }
}
