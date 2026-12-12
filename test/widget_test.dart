import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:apotek_darurat/app.dart';
import 'package:apotek_darurat/controllers/location_controller.dart';
import 'package:apotek_darurat/controllers/medicine_search_controller.dart';
import 'package:apotek_darurat/controllers/results_controller.dart';
import 'package:apotek_darurat/core/app_colors.dart';
import 'package:apotek_darurat/core/app_theme.dart';
import 'package:apotek_darurat/data/json_asset_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_repository.dart';
import 'package:apotek_darurat/domain/area.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/domain/medicine.dart';
import 'package:apotek_darurat/domain/opening_hours.dart';
import 'package:apotek_darurat/domain/pharmacy.dart';
import 'package:apotek_darurat/domain/search_result.dart';
import 'package:apotek_darurat/domain/search_target.dart';
import 'package:apotek_darurat/domain/stock_entry.dart';
import 'package:apotek_darurat/services/action_launcher.dart';
import 'package:apotek_darurat/services/app_clock.dart';
import 'package:apotek_darurat/services/location_provider.dart';
import 'package:apotek_darurat/services/medicine_search_service.dart';
import 'package:apotek_darurat/services/pharmacy_search_service.dart';
import 'package:apotek_darurat/services/route_provider.dart';
import 'package:apotek_darurat/services/substitute_service.dart';
import 'package:apotek_darurat/services/text_matcher.dart';
import 'package:apotek_darurat/ui/screens/detail_screen.dart';
import 'package:apotek_darurat/ui/screens/results_screen.dart';
import 'package:apotek_darurat/ui/widgets/action_button.dart';
import 'package:apotek_darurat/ui/widgets/location_chip.dart';
import 'package:apotek_darurat/ui/widgets/pharmacy_hero_card.dart';
import 'package:apotek_darurat/ui/widgets/pharmacy_map.dart';
import 'package:apotek_darurat/ui/widgets/pharmacy_row.dart';
import 'package:apotek_darurat/ui/widgets/quick_chip.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/services.dart' show CachingAssetBundle;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeClock implements AppClock {
  const _FakeClock(this.fixedNow);

  final DateTime fixedNow;

  @override
  DateTime now() => fixedNow;
}

class _FakeDataSource implements PharmacyDataSource {
  const _FakeDataSource(this.fixedNow);

  final DateTime fixedNow;

  @override
  Future<List<Pharmacy>> loadPharmacies() async => <Pharmacy>[
    Pharmacy(
      id: 'ph01',
      name: 'Apotek Sehat 1',
      address: 'Jl. Danau Tamblingan, Sanur',
      phone: '0361-111111',
      coordinate: Coordinate(lat: -8.6750, lng: 115.2611),
      openingHours: OpeningHours(is24h: true),
      region: 'Sanur',
    ),
    Pharmacy(
      id: 'ph02',
      name: 'Apotek Sehat 2',
      address: 'Jl. Teuku Umar, Denpasar',
      phone: '0361-222222',
      coordinate: Coordinate(lat: -8.6680, lng: 115.2060),
      openingHours: OpeningHours(is24h: false, open: '08:00', close: '22:00'),
      region: 'Denpasar',
    ),
  ];

  @override
  Future<List<Medicine>> loadMedicines() async => <Medicine>[
    OverTheCounterMedicine(
      id: 'md01',
      brand: 'Sanmol',
      activeIngredient: 'Paracetamol',
      strength: '500 mg',
      form: 'Tablet',
      isPopular: true,
    ),
  ];

  @override
  Future<List<StockEntry>> loadStock() async => <StockEntry>[
    StockEntry(
      pharmacyId: 'ph01',
      medicineId: 'md01',
      quantity: 12,
      updatedAt: fixedNow.subtract(const Duration(minutes: 20)),
    ),
    StockEntry(
      pharmacyId: 'ph02',
      medicineId: 'md01',
      quantity: 3,
      updatedAt: fixedNow.subtract(const Duration(hours: 25)),
    ),
  ];
}

class _FakeLocationProvider implements LocationProvider {
  const _FakeLocationProvider(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> current() async => result;
}

class _FakeActionLauncher extends ActionLauncher {
  _FakeActionLauncher({this.navigationResult = true});

  final bool navigationResult;
  final List<String> dialedPhones = <String>[];
  final List<Coordinate> openedDirections = <Coordinate>[];

  @override
  Future<bool> dialPhone(String phoneNumber) async {
    dialedPhones.add(phoneNumber);
    return true;
  }

  @override
  Future<bool> openDirections(Coordinate destination) async {
    openedDirections.add(destination);
    return navigationResult;
  }
}

class _MemoryTileProvider extends TileProvider {
  _MemoryTileProvider();

  static final Uint8List _transparentPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider<Object> getImage(
    TileCoordinates coordinates,
    TileLayer options,
  ) {
    return MemoryImage(_transparentPng);
  }
}

class _FailingTileProvider extends TileProvider {
  @override
  ImageProvider<Object> getImage(
    TileCoordinates coordinates,
    TileLayer options,
  ) {
    return const _FailingImageProvider();
  }
}

class _FailingImageProvider extends ImageProvider<_FailingImageProvider> {
  const _FailingImageProvider();

  @override
  Future<_FailingImageProvider> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<_FailingImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    _FailingImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(
      Future<ImageInfo>.error(Exception('Offline')),
    );
  }
}

void main() {
  testWidgets(
    'Beranda meminta izin sekali, menampilkan chip lokasi, 8 chip obat, dan navigasi',
    (WidgetTester tester) async {
      final LocationController locationController = LocationController(
        locationProvider: _FakeLocationProvider(
          LocationSuccess(Coordinate(lat: -8.6750, lng: 115.2611)),
        ),
      );

      await tester.pumpWidget(
        ApotekDaruratApp(locationController: locationController),
      );
      await tester.pumpAndSettle();

      // Dialog penjelasan satu kalimat muncul saat pertama buka.
      expect(
        find.text(
          'Izinkan lokasi supaya kami bisa mencari apotek terdekat dari posisi Anda.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Izinkan'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(LocationChip, 'Sanur'), findsOneWidget);
      expect(find.text('Cari obat apa?'), findsOneWidget);
      expect(find.text('Darurat medis? Telepon 112'), findsOneWidget);
      expect(find.text('Mode demo: stok simulasi'), findsOneWidget);
      expect(find.byType(QuickChip), findsNWidgets(8));

      // Kolom cari terfokus otomatis.
      final EditableText editable = tester.widget<EditableText>(
        find.byType(EditableText),
      );
      expect(editable.focusNode.hasFocus, isTrue);

      // Ketikan tanpa memilih saran tidak membuka Hasil.
      await tester.enterText(find.byType(TextField), 'paracetmol');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Cari obat apa?'), findsOneWidget);
      expect(find.text('Paracetamol 500 mg (Tablet)'), findsOneWidget);

      // Mengetuk chip membuka Hasil dengan obat terpilih.
      await tester.tap(find.widgetWithText(QuickChip, 'Paracetamol'));
      await tester.pumpAndSettle();
      expect(find.text('Paracetamol 500 mg (Tablet)'), findsOneWidget);
      expect(find.byType(PharmacyHeroCard), findsOneWidget);
      expect(find.text('Terdekat dan buka'), findsOneWidget);
      expect(find.text('Apotek Sehat 1'), findsOneWidget);

      await tester.tap(find.text('Apotek Sehat 1'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Apotek Sehat 1'),
        ),
        findsOneWidget,
      );
      expect(find.text('Jl. Danau Tamblingan No. 12, Sanur'), findsOneWidget);
      expect(
        find.text('Stok adalah perkiraan. Telepon apotek untuk memastikan.'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(PharmacyHeroCard), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Cari obat apa?'), findsOneWidget);

      // Pindah ke area manual lalu balik ke GPS via AreaSheet.
      await tester.tap(find.widgetWithText(LocationChip, 'Sanur'));
      await tester.pumpAndSettle();
      expect(find.text('Gunakan lokasi GPS saat ini'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Ubud'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Ubud'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(LocationChip, 'Ubud'), findsOneWidget);

      await tester.tap(find.widgetWithText(LocationChip, 'Ubud'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gunakan lokasi GPS saat ini'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(LocationChip, 'Sanur'), findsOneWidget);
    },
  );

  testWidgets(
    'Izin ditolak memunculkan 14 area dan memilih Sanur mengubah chip menjadi Sanur',
    (WidgetTester tester) async {
      final LocationController locationController = LocationController(
        locationProvider: const _FakeLocationProvider(
          LocationFailure(LocationFailureReason.permissionDenied),
        ),
      );

      await tester.pumpWidget(
        ApotekDaruratApp(locationController: locationController),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Izinkan'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Lokasi tidak aktif. Pilih area untuk melihat apotek di sekitarnya.',
        ),
        findsOneWidget,
      );
      expect(Area.baliAreas, hasLength(14));

      await tester.tap(find.text('Sanur'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(LocationChip, 'Sanur'), findsOneWidget);
      expect(locationController.selectedArea?.name, 'Sanur');
    },
  );

  test('Token tema terang dan gelap sesuai DESIGN.md', () {
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.light.latar);
    expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.dark.latar);
    expect(AppTheme.light.textTheme.bodyLarge?.fontFamily, AppTheme.fontFamily);
    expect(AppColors.light.rute, const Color(0xFFE0342B));
    expect(AppColors.dark.rute, const Color(0xFFFF6B5E));
    expect(
      AppTheme.light.extension<AppColors>()?.rute,
      const Color(0xFFE0342B),
    );
    expect(AppTheme.dark.extension<AppColors>()?.rute, const Color(0xFFFF6B5E));
    expect(AppTheme.light.colorScheme.error, AppColors.light.darurat);
    expect(AppTheme.dark.colorScheme.error, AppColors.dark.darurat);
  });

  testWidgets('Tema mengikuti pengaturan terang dan gelap sistem', (
    WidgetTester tester,
  ) async {
    final LocationController locationController = LocationController(
      locationProvider: const _FakeLocationProvider(
        LocationFailure(LocationFailureReason.permissionDenied),
      ),
    )..markInitialPromptShown();

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(
      ApotekDaruratApp(locationController: locationController),
    );
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Cari obat apa?'))).brightness,
      Brightness.light,
    );
    expect(
      AppColors.of(tester.element(find.text('Cari obat apa?'))).latar,
      AppColors.light.latar,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Cari obat apa?'))).brightness,
      Brightness.dark,
    );
    expect(
      AppColors.of(tester.element(find.text('Cari obat apa?'))).latar,
      AppColors.dark.latar,
    );

    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  });

  testWidgets(
    'Tombol toggle tema mengganti mode terang dan gelap secara manual',
    (WidgetTester tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      final LocationController locationController = LocationController(
        locationProvider: const _FakeLocationProvider(
          LocationFailure(LocationFailureReason.permissionDenied),
        ),
      )..markInitialPromptShown();

      await tester.pumpWidget(
        ApotekDaruratApp(locationController: locationController),
      );
      await tester.pumpAndSettle();

      expect(
        AppColors.of(tester.element(find.text('Cari obat apa?'))).latar,
        AppColors.light.latar,
      );

      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pumpAndSettle();
      expect(
        AppColors.of(tester.element(find.text('Cari obat apa?'))).latar,
        AppColors.dark.latar,
      );

      await tester.tap(find.byIcon(Icons.light_mode_outlined));
      await tester.pumpAndSettle();
      expect(
        AppColors.of(tester.element(find.text('Cari obat apa?'))).latar,
        AppColors.light.latar,
      );
    },
  );

  testWidgets(
    'Hasil menampilkan hero card, filter Buka sekarang, dan ganti radius tanpa overflow',
    (WidgetTester tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final _FakeClock clock = _FakeClock(DateTime(2026, 5, 1, 1, 0));
      final PharmacyRepository repository = PharmacyRepository(
        dataSource: _FakeDataSource(clock.now()),
      );
      final MedicineSearchController searchController =
          MedicineSearchController(
            repository: repository,
            searchService: MedicineSearchService(
              repository: repository,
              matcher: const FuzzyMatcher(),
            ),
          );
      await searchController.initialize();

      final ResultsController resultsController = ResultsController(
        repository: repository,
        searchService: PharmacySearchService(
          repository: repository,
          clock: clock,
        ),
      );
      final LocationController locationController = LocationController(
        locationProvider: _FakeLocationProvider(
          LocationSuccess(Coordinate(lat: -8.6750, lng: 115.2611)),
        ),
      )..markInitialPromptShown();
      await locationController.requestGpsLocation();

      await tester.pumpWidget(
        ApotekDaruratApp(
          searchController: searchController,
          locationController: locationController,
          resultsController: resultsController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.widgetWithText(QuickChip, 'Paracetamol'));
      await tester.tap(find.widgetWithText(QuickChip, 'Paracetamol'));
      await tester.pumpAndSettle();

      expect(find.text('Dekat posisi Anda · 5 km'), findsOneWidget);
      expect(find.text('Terdekat dan buka'), findsOneWidget);
      expect(find.text('Apotek Sehat 1'), findsOneWidget);
      expect(find.text('Tersedia'), findsOneWidget);
      expect(find.text('Telepon'), findsOneWidget);
      expect(find.text('Navigasi'), findsOneWidget);
      expect(
        tester
            .widget<ActionButton>(find.widgetWithText(ActionButton, 'Navigasi'))
            .isPrimary,
        isTrue,
      );
      expect(
        tester
            .widget<ActionButton>(find.widgetWithText(ActionButton, 'Telepon'))
            .isPrimary,
        isFalse,
      );
      expect(tester.widget<Text>(find.text('0,0 km')).style?.fontSize, 32);
      expect(find.textContaining('Stok dicek'), findsOneWidget);
      expect(find.byType(PharmacyRow), findsNothing);

      // Ganti radius ke 10 km: ph02 masih tersaring karena tutup pukul 01.00.
      await tester.tap(find.text('5 km'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dalam 10 km'));
      await tester.pumpAndSettle();
      expect(find.text('Dekat posisi Anda · 10 km'), findsOneWidget);
      expect(find.text('10 km'), findsOneWidget);
      expect(find.text('Apotek Sehat 2'), findsNothing);

      // Matikan filter Buka sekarang: ph02 tampil di baris biasa dengan status Tutup.
      await tester.tap(find.text('Buka sekarang'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Apotek Sehat 2'), 200);
      await tester.pumpAndSettle();
      expect(find.byType(PharmacyRow), findsOneWidget);
      expect(find.text('Apotek Sehat 2'), findsOneWidget);
      expect(find.text('Tutup'), findsOneWidget);
    },
  );

  testWidgets(
    'Tautan 112, Telepon, Navigasi, dan Detail terhubung ke ActionLauncher',
    (WidgetTester tester) async {
      final _FakeClock clock = _FakeClock(DateTime(2026, 5, 1, 1, 0));
      final _FakeActionLauncher actionLauncher = _FakeActionLauncher();
      final PharmacyRepository repository = PharmacyRepository(
        dataSource: _FakeDataSource(clock.now()),
      );
      final MedicineSearchController searchController =
          MedicineSearchController(
            repository: repository,
            searchService: MedicineSearchService(
              repository: repository,
              matcher: const FuzzyMatcher(),
            ),
          );
      await searchController.initialize();

      final ResultsController resultsController = ResultsController(
        repository: repository,
        searchService: PharmacySearchService(
          repository: repository,
          clock: clock,
        ),
      );
      final LocationController locationController = LocationController(
        locationProvider: _FakeLocationProvider(
          LocationSuccess(Coordinate(lat: -8.6750, lng: 115.2611)),
        ),
      )..markInitialPromptShown();
      await locationController.requestGpsLocation();

      await tester.pumpWidget(
        ApotekDaruratApp(
          searchController: searchController,
          locationController: locationController,
          resultsController: resultsController,
          actionLauncher: actionLauncher,
        ),
      );
      await tester.pumpAndSettle();

      // Tautan 112 membuka dialer berisi 112.
      await tester.ensureVisible(find.text('Darurat medis? Telepon 112'));
      await tester.tap(find.text('Darurat medis? Telepon 112'));
      await tester.pumpAndSettle();
      expect(actionLauncher.dialedPhones, <String>['112']);

      // Buka Hasil dan uji tombol Telepon & Navigasi pada kartu teratas.
      await tester.ensureVisible(find.widgetWithText(QuickChip, 'Paracetamol'));
      await tester.tap(find.widgetWithText(QuickChip, 'Paracetamol'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ActionButton, 'Telepon'));
      await tester.tap(find.widgetWithText(ActionButton, 'Navigasi'));
      await tester.pumpAndSettle();
      expect(actionLauncher.dialedPhones, <String>['112', '0361-111111']);
      expect(actionLauncher.openedDirections, hasLength(1));
      expect(actionLauncher.openedDirections.single.lat, -8.6750);

      // Ketuk kartu untuk masuk ke Detail, verifikasi konten & tombol menempel di bawah.
      await tester.tap(find.text('Apotek Sehat 1'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Apotek Sehat 1'),
        ),
        findsOneWidget,
      );
      expect(find.text('Sanmol (Paracetamol 500 mg, Tablet)'), findsOneWidget);
      expect(find.text('Jl. Danau Tamblingan, Sanur'), findsOneWidget);
      expect(find.text('Buka 24 jam'), findsOneWidget);

      await tester.tap(find.widgetWithText(ActionButton, 'Telepon'));
      await tester.tap(find.widgetWithText(ActionButton, 'Navigasi'));
      await tester.pumpAndSettle();
      expect(actionLauncher.dialedPhones, <String>[
        '112',
        '0361-111111',
        '0361-111111',
      ]);
      expect(actionLauncher.openedDirections, hasLength(2));
    },
  );

  testWidgets(
    'PharmacyMap menampilkan pin, garis rute, atribusi OSM, label manual, dan cadangan offline',
    (WidgetTester tester) async {
      final DateTime now = DateTime(2026, 5, 1, 1, 0);
      final Coordinate origin = Coordinate(lat: -8.6750, lng: 115.2611);
      final Coordinate destination = Coordinate(lat: -8.6680, lng: 115.2060);
      final double distanceKm = origin.distanceKmTo(destination);
      final String distanceText = formatDistanceKm(distanceKm);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: PharmacyMap(
              origin: origin,
              destination: destination,
              pharmacyName: 'Apotek Sehat 2',
              userLabel: 'Sanur',
              distanceKm: distanceKm,
              routeProvider: const StraightLineRouteProvider(),
              tileProvider: _MemoryTileProvider(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('Sanur'), findsOneWidget);
      expect(find.text('Apotek Sehat 2'), findsOneWidget);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      expect(
        find.text('Garis lurus, $distanceText. Rute jalan: ketuk Navigasi.'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          'Peta lokasi Apotek Sehat 2, garis lurus $distanceText dari Sanur.',
        ),
        findsOneWidget,
      );

      final PolylineLayer polylineLayer = tester.widget<PolylineLayer>(
        find.byType(PolylineLayer),
      );
      expect(polylineLayer.polylines.single.color, AppColors.light.rute);

      // Simulasikan lokasi manual di DetailScreen menampilkan jarak dari nama area.
      final LocationController manualLocation = LocationController(
        locationProvider: const _FakeLocationProvider(
          LocationFailure(LocationFailureReason.permissionDenied),
        ),
      )..markInitialPromptShown();
      manualLocation.selectArea(
        Area.baliAreas.firstWhere((Area area) => area.name == 'Sanur'),
      );

      final SearchResult sampleResult = SearchResult(
        pharmacy: Pharmacy(
          id: 'ph02',
          name: 'Apotek Sehat 2',
          address: 'Jl. Teuku Umar No. 45, Denpasar',
          phone: '+62361000102',
          coordinate: destination,
          openingHours: OpeningHours(
            is24h: false,
            open: '08:00',
            close: '22:00',
          ),
          region: 'Denpasar',
        ),
        medicine: OverTheCounterMedicine(
          id: 'md01',
          brand: 'Sanmol',
          activeIngredient: 'Paracetamol',
          strength: '500 mg',
          form: 'Tablet',
        ),
        stockEntry: StockEntry(
          pharmacyId: 'ph02',
          medicineId: 'md01',
          quantity: 3,
          updatedAt: now.subtract(const Duration(minutes: 15)),
        ),
        distanceKm: distanceKm,
        isOpen: false,
      );

      await tester.pumpWidget(
        AppScope(
          medicineSearchController: MedicineSearchController(
            repository: PharmacyRepository(dataSource: _FakeDataSource(now)),
            searchService: MedicineSearchService(
              repository: PharmacyRepository(dataSource: _FakeDataSource(now)),
              matcher: const FuzzyMatcher(),
            ),
          ),
          locationController: manualLocation,
          resultsController: ResultsController(
            repository: PharmacyRepository(dataSource: _FakeDataSource(now)),
            searchService: PharmacySearchService(
              repository: PharmacyRepository(dataSource: _FakeDataSource(now)),
              clock: _FakeClock(now),
            ),
          ),
          actionLauncher: _FakeActionLauncher(),
          routeProvider: const StraightLineRouteProvider(),
          clock: _FakeClock(now),
          themeMode: ThemeMode.dark,
          onToggleTheme: (_) {},
          child: MaterialApp(
            theme: AppTheme.dark,
            home: DetailScreen(result: sampleResult, referenceTime: now),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('$distanceText dari Sanur'), findsOneWidget);

      // Simulasikan gagal muat ubin (tanpa internet): peta diganti pesan offline.
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: PharmacyMap(
              origin: origin,
              destination: destination,
              pharmacyName: 'Apotek Sehat 2',
              userLabel: 'Sanur',
              distanceKm: distanceKm,
              routeProvider: const StraightLineRouteProvider(),
              tileProvider: _FailingTileProvider(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Peta butuh internet. Alamat ada di atas.'),
        findsOneWidget,
      );
      expect(find.byType(FlutterMap), findsNothing);
    },
  );

  testWidgets(
    'Skenario C, obat resep, data lama >24 jam, luar Bali, dan gagal navigasi',
    (WidgetTester tester) async {
      final DateTime demoNight = DateTime(2026, 5, 1, 1, 0);
      final Coordinate sanur = Coordinate(lat: -8.6750, lng: 115.2611);
      final Coordinate denpasar = Coordinate(lat: -8.6680, lng: 115.2060);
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
      final PrescriptionMedicine amoxsan = PrescriptionMedicine(
        id: 'md04',
        brand: 'Amoxsan',
        activeIngredient: 'Amoxicillin',
        strength: '500 mg',
        form: 'Kapsul',
      );
      final _S7DataSource dataSource = _S7DataSource(
        pharmacies: <Pharmacy>[
          Pharmacy(
            id: 'ph01',
            name: 'Apotek Sehat 1',
            address: 'Jl. Danau Tamblingan No. 12, Sanur',
            phone: '+62361000101',
            coordinate: sanur,
            openingHours: OpeningHours(is24h: true),
            region: 'Sanur',
          ),
          Pharmacy(
            id: 'ph02',
            name: 'Apotek Sehat 2',
            address: 'Jl. Teuku Umar No. 45, Denpasar',
            phone: '+62361000102',
            coordinate: denpasar,
            openingHours: OpeningHours(
              is24h: false,
              open: '08:00',
              close: '22:00',
            ),
            region: 'Denpasar',
          ),
        ],
        medicines: <Medicine>[sanmol, biogesic, amoxsan],
        stocks: <StockEntry>[
          StockEntry(
            pharmacyId: 'ph01',
            medicineId: 'md01',
            quantity: 12,
            updatedAt: demoNight.subtract(const Duration(minutes: 15)),
          ),
          StockEntry(
            pharmacyId: 'ph02',
            medicineId: 'md04',
            quantity: 8,
            updatedAt: demoNight.subtract(const Duration(hours: 25)),
          ),
        ],
      );
      final PharmacyRepository repository = PharmacyRepository(
        dataSource: dataSource,
      );
      final ResultsController resultsController = ResultsController(
        repository: repository,
        searchService: PharmacySearchService(
          repository: repository,
          clock: _FakeClock(demoNight),
        ),
        substituteService: SubstituteService(repository: repository),
      );
      final LocationController locationController = LocationController(
        locationProvider: _FakeLocationProvider(LocationSuccess(sanur)),
      )..markInitialPromptShown();
      await locationController.requestGpsLocation();

      Future<void> pumpResults(
        SearchTarget target, {
        _FakeActionLauncher? launcher,
      }) async {
        await tester.pumpWidget(
          AppScope(
            medicineSearchController: MedicineSearchController(
              repository: repository,
              searchService: MedicineSearchService(
                repository: repository,
                matcher: const FuzzyMatcher(),
              ),
            ),
            locationController: locationController,
            resultsController: resultsController,
            actionLauncher:
                launcher ?? _FakeActionLauncher(navigationResult: false),
            routeProvider: const StraightLineRouteProvider(),
            clock: _FakeClock(demoNight),
            themeMode: ThemeMode.light,
            onToggleTheme: (_) {},
            child: MaterialApp(
              key: UniqueKey(),
              theme: AppTheme.light,
              home: ResultsScreen(key: UniqueKey(), target: target),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      // 1. Skenario C: Biogesic kosong -> perluas radius + pilih pengganti Sanmol.
      await pumpResults(BrandTarget(biogesic));
      expect(
        find.text(
          'Tidak ada apotek buka yang punya Biogesic (Paracetamol 500 mg) dalam 5 km.',
        ),
        findsOneWidget,
      );
      expect(find.text('Cari sampai 10 km'), findsOneWidget);
      await tester.tap(find.text('Lihat obat pengganti'));
      await tester.pumpAndSettle();
      expect(find.text('Obat pengganti dengan zat aktif sama'), findsOneWidget);
      await tester.tap(find.text('Sanmol'));
      await tester.pumpAndSettle();
      expect(find.text('Apotek Sehat 1'), findsOneWidget);

      // Gagal Navigasi menampilkan pesan sesuai DESIGN.md.
      await tester.tap(find.widgetWithText(ActionButton, 'Navigasi'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Navigasi tidak bisa dibuka. Periksa internet atau aplikasi peta Anda.',
        ),
        findsOneWidget,
      );

      // 2. Obat resep + stok > 24 jam tampil lencana dan peringatan di Hasil & Detail.
      await pumpResults(BrandTarget(amoxsan));
      await tester.tap(find.text('Cari sampai 10 km'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buka sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Perlu resep'), findsOneWidget);
      expect(find.text('Data lama, hubungi apotek'), findsOneWidget);
      expect(
        find.text(
          'Obat ini perlu resep dokter. Hubungi apotek sebelum datang.',
        ),
        findsOneWidget,
      );

      // Masuk ke DetailScreen: lencana resep, data lama, dan peringatan tetap tampil.
      await tester.tap(find.text('Apotek Sehat 2'));
      await tester.pumpAndSettle();
      expect(find.text('Perlu resep'), findsOneWidget);
      expect(find.text('Data lama, hubungi apotek'), findsOneWidget);
      expect(
        find.text(
          'Obat ini perlu resep dokter. Hubungi apotek sebelum datang.',
        ),
        findsOneWidget,
      );

      // 3. Koordinat di luar Bali menampilkan pesan cakupan.
      final LocationController outsideLocation = LocationController(
        locationProvider: _FakeLocationProvider(
          LocationSuccess(Coordinate(lat: -6.2088, lng: 106.8456)),
        ),
      )..markInitialPromptShown();
      await outsideLocation.requestGpsLocation();
      await tester.pumpWidget(
        AppScope(
          medicineSearchController: MedicineSearchController(
            repository: repository,
            searchService: MedicineSearchService(
              repository: repository,
              matcher: const FuzzyMatcher(),
            ),
          ),
          locationController: outsideLocation,
          resultsController: resultsController,
          actionLauncher: _FakeActionLauncher(),
          routeProvider: const StraightLineRouteProvider(),
          clock: _FakeClock(demoNight),
          themeMode: ThemeMode.light,
          onToggleTheme: (_) {},
          child: MaterialApp(
            key: UniqueKey(),
            theme: AppTheme.light,
            home: ResultsScreen(key: UniqueKey(), target: BrandTarget(sanmol)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Layanan ini baru mencakup Bali. Pilih area untuk melanjutkan.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'S8: tekan lama atur jam simulasi 01.00 dan jalankan skenario A, B, C berurutan',
    (WidgetTester tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      final SimulatedClock simulatedClock = SimulatedClock();
      final PharmacyRepository repository = PharmacyRepository(
        dataSource: JsonAssetDataSource(
          now: simulatedClock.now,
          bundle: _LocalAssetBundle(),
        ),
      );
      await repository.load();

      final MedicineSearchController searchController =
          MedicineSearchController(
            repository: repository,
            searchService: MedicineSearchService(
              repository: repository,
              matcher: const FuzzyMatcher(),
            ),
          );
      await searchController.initialize();

      final ResultsController resultsController = ResultsController(
        repository: repository,
        searchService: PharmacySearchService(
          repository: repository,
          clock: simulatedClock,
        ),
        substituteService: SubstituteService(repository: repository),
      );

      final LocationController locationController = LocationController(
        locationProvider: _FakeLocationProvider(
          LocationSuccess(Coordinate(lat: -8.6750, lng: 115.2611)),
        ),
      )..markInitialPromptShown();
      await locationController.requestGpsLocation();

      await tester.pumpWidget(
        ApotekDaruratApp(
          searchController: searchController,
          locationController: locationController,
          resultsController: resultsController,
          clock: simulatedClock,
        ),
      );
      await tester.pumpAndSettle();

      // Tekan lama nama aplikasi untuk menyetel jam simulasi 01.00.
      await tester.longPress(find.text('ApotekDarurat'));
      await tester.pumpAndSettle();
      expect(find.text('Jam simulasi demo'), findsOneWidget);
      await tester.ensureVisible(find.text('Set 01.00 (demo malam)'));
      await tester.tap(find.text('Set 01.00 (demo malam)'));
      await tester.pumpAndSettle();
      expect(simulatedClock.isSimulated, isTrue);
      expect(simulatedClock.now().hour, 1);
      expect(find.text('Jam simulasi: 01.00'), findsOneWidget);

      // Skenario A: ketuk chip Paracetamol -> Apotek Sehat 1 (24 jam, Sanur).
      await tester.ensureVisible(find.widgetWithText(QuickChip, 'Paracetamol'));
      await tester.tap(find.widgetWithText(QuickChip, 'Paracetamol'));
      await tester.pumpAndSettle();
      expect(find.text('Terdekat dan buka'), findsOneWidget);
      expect(find.text('Apotek Sehat 1'), findsOneWidget);
      expect(find.bySemanticsLabel('Telepon Apotek Sehat 1'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Skenario B: cari Panadol -> ph01 stok 0 dilewati, Apotek Sehat 3 (18-02) tampil.
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Panadol');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Panadol (Paracetamol 500 mg)'));
      await tester.tap(find.text('Panadol (Paracetamol 500 mg)'));
      await tester.pumpAndSettle();
      expect(find.text('Apotek Sehat 3'), findsOneWidget);
      expect(find.text('Apotek Sehat 1'), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Skenario C: cari Biogesic -> kosong dalam 5 km -> pilih pengganti Sanmol -> Apotek Sehat 1.
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Biogesic');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Biogesic (Paracetamol 500 mg)'));
      await tester.tap(find.text('Biogesic (Paracetamol 500 mg)'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Tidak ada apotek buka yang punya Biogesic (Paracetamol 500 mg) dalam 5 km.',
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Lihat obat pengganti'));
      await tester.tap(find.text('Lihat obat pengganti'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sanmol'));
      await tester.tap(find.text('Sanmol'));
      await tester.pumpAndSettle();
      expect(find.text('Apotek Sehat 1'), findsOneWidget);
    },
  );

  testWidgets(
    'Navigasi 3 tab (Cari, Apotek, Darurat) berjalan baik di mode terang/gelap dan teks 200%',
    (WidgetTester tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final SimulatedClock simulatedClock = SimulatedClock()
        ..setHourMinute(10, 0);
      final PharmacyRepository repository = PharmacyRepository(
        dataSource: JsonAssetDataSource(
          now: simulatedClock.now,
          bundle: _LocalAssetBundle(),
        ),
      );
      await repository.load();

      final MedicineSearchController searchController =
          MedicineSearchController(
            repository: repository,
            searchService: MedicineSearchService(
              repository: repository,
              matcher: const FuzzyMatcher(),
            ),
          );
      await searchController.initialize();

      final ResultsController resultsController = ResultsController(
        repository: repository,
        searchService: PharmacySearchService(
          repository: repository,
          clock: simulatedClock,
        ),
        substituteService: SubstituteService(repository: repository),
      );

      final LocationController locationController = LocationController(
        locationProvider: _FakeLocationProvider(
          LocationSuccess(Coordinate(lat: -8.6750, lng: 115.2611)),
        ),
      )..markInitialPromptShown();
      await locationController.requestGpsLocation();

      final _FakeActionLauncher actionLauncher = _FakeActionLauncher();

      await tester.pumpWidget(
        ApotekDaruratApp(
          searchController: searchController,
          locationController: locationController,
          resultsController: resultsController,
          actionLauncher: actionLauncher,
          clock: simulatedClock,
        ),
      );
      await tester.pumpAndSettle();

      // Tab 1: Cari tampil.
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Cari obat apa?'), findsOneWidget);

      // Pindah ke tab Apotek.
      await tester.tap(find.text('Apotek'));
      await tester.pumpAndSettle();
      expect(find.text('Apotek sekitar'), findsOneWidget);
      expect(find.text('Terdekat dan buka'), findsOneWidget);
      expect(find.text('Apotek Sehat 1'), findsOneWidget);

      // Filter 24 jam tetap menampilkan Apotek Sehat 1.
      await tester.tap(find.text('24 jam'));
      await tester.pumpAndSettle();
      expect(find.text('Apotek Sehat 1'), findsOneWidget);

      // Ketuk apotek membuka DetailScreen mode direktori.
      await tester.tap(find.text('Apotek Sehat 1'));
      await tester.pumpAndSettle();
      expect(find.byType(DetailScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Pindah ke tab Darurat dan uji tombol 112 + toggle tema gelap.
      await tester.tap(find.text('Darurat'));
      await tester.pumpAndSettle();
      expect(find.text('Darurat medis'), findsOneWidget);
      await tester.ensureVisible(find.text('Telepon 112'));
      await tester.tap(find.text('Telepon 112'));
      await tester.pumpAndSettle();
      expect(actionLauncher.dialedPhones, contains('112'));

      await tester.scrollUntilVisible(
        find.text('Tema aplikasi'),
        250,
        scrollable: find.byType(Scrollable),
      );
      await tester.tap(find.text('Tema aplikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Mode gelap aktif'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'S6c: PharmacyMap menampilkan rute OSRM dan cadangan saat gagal',
    (WidgetTester tester) async {
      final Coordinate origin = Coordinate(lat: -8.6750, lng: 115.2611);
      final Coordinate destination = Coordinate(lat: -8.6680, lng: 115.2060);
      final double straightKm = origin.distanceKmTo(destination);
      final String straightText = formatDistanceKm(straightKm);

      final OsrmRouteProvider okRoute = OsrmRouteProvider(
        fetchJson: (_) async => <String, dynamic>{
          'code': 'Ok',
          'routes': <dynamic>[
            <String, dynamic>{
              'distance': 1200.0,
              'geometry': <String, dynamic>{
                'coordinates': <dynamic>[
                  <double>[115.2611, -8.6750],
                  <double>[115.2300, -8.6710],
                  <double>[115.2060, -8.6680],
                ],
              },
            },
          ],
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: PharmacyMap(
              origin: origin,
              destination: destination,
              pharmacyName: 'Apotek Sehat 2',
              userLabel: 'Sanur',
              distanceKm: straightKm,
              routeProvider: okRoute,
              tileProvider: _MemoryTileProvider(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('$straightText garis lurus, rute 1,2 km'),
        findsOneWidget,
      );
      final PolylineLayer okLayer = tester.widget<PolylineLayer>(
        find.byType(PolylineLayer),
      );
      expect(okLayer.polylines.single.points, hasLength(3));

      final OsrmRouteProvider failedRoute = OsrmRouteProvider(
        fetchJson: (_) async => throw const SocketException('Timeout'),
      );

      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.light,
          home: Scaffold(
            body: PharmacyMap(
              origin: origin,
              destination: destination,
              pharmacyName: 'Apotek Sehat 2',
              userLabel: 'Sanur',
              distanceKm: straightKm,
              routeProvider: failedRoute,
              tileProvider: _MemoryTileProvider(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Rute jalan tidak tersedia · garis lurus $straightText'),
        findsOneWidget,
      );
    },
  );
}

class _S7DataSource implements PharmacyDataSource {
  const _S7DataSource({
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

class _LocalAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final Uint8List bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(bytes);
  }
}
