import 'package:apotek_darurat/app.dart';
import 'package:apotek_darurat/core/app_colors.dart';
import 'package:apotek_darurat/core/app_theme.dart';
import 'package:apotek_darurat/ui/widgets/quick_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Beranda menampilkan 8 chip, saran ketikan, dan navigasi ke Hasil & Detail', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ApotekDaruratApp());
    await tester.pumpAndSettle();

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
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(const ApotekDaruratApp());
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
