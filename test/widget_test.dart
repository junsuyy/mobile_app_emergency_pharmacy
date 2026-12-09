import 'package:apotek_darurat/app.dart';
import 'package:apotek_darurat/controllers/location_controller.dart';
import 'package:apotek_darurat/core/app_colors.dart';
import 'package:apotek_darurat/core/app_theme.dart';
import 'package:apotek_darurat/domain/area.dart';
import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/services/location_provider.dart';
import 'package:apotek_darurat/ui/widgets/location_chip.dart';
import 'package:apotek_darurat/ui/widgets/quick_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeLocationProvider implements LocationProvider {
  const _FakeLocationProvider(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> current() async => result;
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
    expect(find.text('Daftar apotek berstok'), findsOneWidget);
    expect(find.text('Paracetamol 500 mg (Tablet)'), findsOneWidget);

    await tester.tap(find.text('Buka detail apotek'));
    await tester.pumpAndSettle();
    expect(find.text('Info lengkap apotek'), findsOneWidget);

    await tester.tap(find.text('Kembali ke hasil'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar apotek berstok'), findsOneWidget);

    await tester.tap(find.text('Kembali ke beranda'));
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
}
