import 'package:apotek_darurat/app.dart';
import 'package:apotek_darurat/core/app_colors.dart';
import 'package:apotek_darurat/core/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Beranda, Hasil, dan Detail dapat dibuka berurutan dan kembali', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ApotekDaruratApp());

    expect(find.text('Cari obat apa?'), findsOneWidget);

    await tester.tap(find.text('Buka hasil pencarian'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar apotek berstok'), findsOneWidget);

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
  });
}
