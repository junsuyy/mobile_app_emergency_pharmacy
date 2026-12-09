import 'package:apotek_darurat/app.dart';
import 'package:apotek_darurat/controllers/location_controller.dart';
import 'package:apotek_darurat/controllers/medicine_search_controller.dart';
import 'package:apotek_darurat/controllers/results_controller.dart';
import 'package:apotek_darurat/core/app_colors.dart';
import 'package:apotek_darurat/core/app_theme.dart';
import 'package:apotek_darurat/data/pharmacy_data_source.dart';
import 'package:apotek_darurat/data/pharmacy_repository.dart';
import 'package:apotek_darurat/domain/area.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/domain/medicine.dart';
import 'package:apotek_darurat/domain/opening_hours.dart';
import 'package:apotek_darurat/domain/pharmacy.dart';
import 'package:apotek_darurat/domain/stock_entry.dart';
import 'package:apotek_darurat/services/action_launcher.dart';
import 'package:apotek_darurat/services/app_clock.dart';
import 'package:apotek_darurat/services/location_provider.dart';
import 'package:apotek_darurat/services/medicine_search_service.dart';
import 'package:apotek_darurat/services/pharmacy_search_service.dart';
import 'package:apotek_darurat/services/text_matcher.dart';
import 'package:apotek_darurat/ui/widgets/action_button.dart';
import 'package:apotek_darurat/ui/widgets/location_chip.dart';
import 'package:apotek_darurat/ui/widgets/pharmacy_hero_card.dart';
import 'package:apotek_darurat/ui/widgets/pharmacy_row.dart';
import 'package:apotek_darurat/ui/widgets/quick_chip.dart';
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
    return true;
  }
}

void main() {
  testWidgets('Beranda meminta izin sekali, menampilkan chip lokasi, 8 chip obat, dan navigasi', (
    WidgetTester tester,
  ) async {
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
      find.text('Izinkan lokasi supaya kami bisa mencari apotek terdekat dari posisi Anda.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Izinkan'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(LocationChip, 'Lokasi Anda'), findsOneWidget);
    expect(find.text('Cari obat apa?'), findsOneWidget);
    expect(find.text('Darurat medis? Telepon 112'), findsOneWidget);
    expect(find.text('Mode demo: stok simulasi'), findsOneWidget);
    expect(find.byType(QuickChip), findsNWidgets(8));

    // Kolom cari terfokus otomatis.
    final EditableText editable = tester.widget<EditableText>(find.byType(EditableText));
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
    expect(find.text('Detail apotek'), findsOneWidget);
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
  });

  testWidgets('Izin ditolak memunculkan 14 area dan memilih Sanur mengubah chip menjadi Sanur', (
    WidgetTester tester,
  ) async {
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
      find.text('Lokasi tidak aktif. Pilih area untuk melihat apotek di sekitarnya.'),
      findsOneWidget,
    );
    expect(Area.baliAreas, hasLength(14));

    await tester.tap(find.text('Sanur'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(LocationChip, 'Sanur'), findsOneWidget);
    expect(locationController.selectedArea?.name, 'Sanur');
  });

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
    expect(
      AppTheme.dark.extension<AppColors>()?.rute,
      const Color(0xFFFF6B5E),
    );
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

  testWidgets('Hasil menampilkan hero card, filter Buka sekarang, dan ganti radius tanpa overflow', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final _FakeClock clock = _FakeClock(DateTime(2026, 5, 1, 1, 0));
    final PharmacyRepository repository = PharmacyRepository(
      dataSource: _FakeDataSource(clock.now()),
    );
    final MedicineSearchController searchController = MedicineSearchController(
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

    expect(find.text('Terdekat dan buka'), findsOneWidget);
    expect(find.text('Apotek Sehat 1'), findsOneWidget);
    expect(find.text('Tersedia'), findsOneWidget);
    expect(find.text('Telepon'), findsOneWidget);
    expect(find.text('Navigasi'), findsOneWidget);
    expect(find.textContaining('Diperbarui'), findsOneWidget);
    expect(find.byType(PharmacyRow), findsNothing);

    // Ganti radius ke 10 km: ph02 masih tersaring karena tutup pukul 01.00.
    await tester.tap(find.text('Dalam 5 km'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dalam 10 km'));
    await tester.pumpAndSettle();
    expect(find.text('Dalam 10 km'), findsOneWidget);
    expect(find.text('Apotek Sehat 2'), findsNothing);

    // Matikan filter Buka sekarang: ph02 tampil di baris biasa dengan status Tutup.
    await tester.tap(find.text('Buka sekarang'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Apotek Sehat 2'), 200);
    await tester.pumpAndSettle();
    expect(find.byType(PharmacyRow), findsOneWidget);
    expect(find.text('Apotek Sehat 2'), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);
  });

  testWidgets('Tautan 112, Telepon, Navigasi, dan Detail terhubung ke ActionLauncher', (
    WidgetTester tester,
  ) async {
    final _FakeClock clock = _FakeClock(DateTime(2026, 5, 1, 1, 0));
    final _FakeActionLauncher actionLauncher = _FakeActionLauncher();
    final PharmacyRepository repository = PharmacyRepository(
      dataSource: _FakeDataSource(clock.now()),
    );
    final MedicineSearchController searchController = MedicineSearchController(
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
    expect(find.text('Detail apotek'), findsOneWidget);
    expect(find.text('Sanmol (Paracetamol 500 mg, Tablet)'), findsOneWidget);
    expect(find.text('Jl. Danau Tamblingan, Sanur'), findsOneWidget);
    expect(find.text('Buka 24 jam'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActionButton, 'Telepon'));
    await tester.tap(find.widgetWithText(ActionButton, 'Navigasi'));
    await tester.pumpAndSettle();
    expect(
      actionLauncher.dialedPhones,
      <String>['112', '0361-111111', '0361-111111'],
    );
    expect(actionLauncher.openedDirections, hasLength(2));
  });
}
