import 'package:material_ui/material_ui.dart';

/// Encapsulation & inheritance: stores light and dark design color tokens inside a ThemeExtension.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.latar,
    required this.permukaan,
    required this.permukaan2,
    required this.garis,
    required this.teks,
    required this.teks2,
    required this.hijau,
    required this.diAtasHijau,
    required this.tersediaBg,
    required this.tersediaFg,
    required this.terbatasBg,
    required this.terbatasFg,
    required this.tutupBg,
    required this.tutupFg,
    required this.darurat,
    required this.rute,
  });

  final Color latar;
  final Color permukaan;
  final Color permukaan2;
  final Color garis;
  final Color teks;
  final Color teks2;
  final Color hijau;
  final Color diAtasHijau;
  final Color tersediaBg;
  final Color tersediaFg;
  final Color terbatasBg;
  final Color terbatasFg;
  final Color tutupBg;
  final Color tutupFg;
  final Color darurat;
  final Color rute;

  static const AppColors light = AppColors(
    latar: Color(0xFFF5F7F4),
    permukaan: Color(0xFFFFFFFF),
    permukaan2: Color(0xFFEAEFEA),
    garis: Color(0xFFCAD5CA),
    teks: Color(0xFF132018),
    teks2: Color(0xFF4C5E51),
    hijau: Color(0xFF165B3D),
    diAtasHijau: Color(0xFFFFFFFF),
    tersediaBg: Color(0xFFDCEAD8),
    tersediaFg: Color(0xFF14532D),
    terbatasBg: Color(0xFFFDF1D8),
    terbatasFg: Color(0xFF8A4B00),
    tutupBg: Color(0xFFE6EBE6),
    tutupFg: Color(0xFF4C5E51),
    darurat: Color(0xFFB3261E),
    rute: Color(0xFFE0342B),
  );

  static const AppColors dark = AppColors(
    latar: Color(0xFF0D1410),
    permukaan: Color(0xFF152019),
    permukaan2: Color(0xFF1F2D24),
    garis: Color(0xFF314237),
    teks: Color(0xFFDDE8E0),
    teks2: Color(0xFF9BAFA0),
    hijau: Color(0xFF69CE8C),
    diAtasHijau: Color(0xFF072110),
    tersediaBg: Color(0xFF163623),
    tersediaFg: Color(0xFF8FE0AB),
    terbatasBg: Color(0xFF3A2B0C),
    terbatasFg: Color(0xFFF2C36B),
    tutupBg: Color(0xFF1F2D24),
    tutupFg: Color(0xFF9BAFA0),
    darurat: Color(0xFFFF8A80),
    rute: Color(0xFFFF6B5E),
  );

  static AppColors of(BuildContext context) {
    final AppColors? tokens = Theme.of(context).extension<AppColors>();
    assert(
      tokens != null,
      'AppColors ThemeExtension is missing from ThemeData.',
    );
    return tokens!;
  }

  @override
  AppColors copyWith({
    Color? latar,
    Color? permukaan,
    Color? permukaan2,
    Color? garis,
    Color? teks,
    Color? teks2,
    Color? hijau,
    Color? diAtasHijau,
    Color? tersediaBg,
    Color? tersediaFg,
    Color? terbatasBg,
    Color? terbatasFg,
    Color? tutupBg,
    Color? tutupFg,
    Color? darurat,
    Color? rute,
  }) {
    return AppColors(
      latar: latar ?? this.latar,
      permukaan: permukaan ?? this.permukaan,
      permukaan2: permukaan2 ?? this.permukaan2,
      garis: garis ?? this.garis,
      teks: teks ?? this.teks,
      teks2: teks2 ?? this.teks2,
      hijau: hijau ?? this.hijau,
      diAtasHijau: diAtasHijau ?? this.diAtasHijau,
      tersediaBg: tersediaBg ?? this.tersediaBg,
      tersediaFg: tersediaFg ?? this.tersediaFg,
      terbatasBg: terbatasBg ?? this.terbatasBg,
      terbatasFg: terbatasFg ?? this.terbatasFg,
      tutupBg: tutupBg ?? this.tutupBg,
      tutupFg: tutupFg ?? this.tutupFg,
      darurat: darurat ?? this.darurat,
      rute: rute ?? this.rute,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      latar: Color.lerp(latar, other.latar, t)!,
      permukaan: Color.lerp(permukaan, other.permukaan, t)!,
      permukaan2: Color.lerp(permukaan2, other.permukaan2, t)!,
      garis: Color.lerp(garis, other.garis, t)!,
      teks: Color.lerp(teks, other.teks, t)!,
      teks2: Color.lerp(teks2, other.teks2, t)!,
      hijau: Color.lerp(hijau, other.hijau, t)!,
      diAtasHijau: Color.lerp(diAtasHijau, other.diAtasHijau, t)!,
      tersediaBg: Color.lerp(tersediaBg, other.tersediaBg, t)!,
      tersediaFg: Color.lerp(tersediaFg, other.tersediaFg, t)!,
      terbatasBg: Color.lerp(terbatasBg, other.terbatasBg, t)!,
      terbatasFg: Color.lerp(terbatasFg, other.terbatasFg, t)!,
      tutupBg: Color.lerp(tutupBg, other.tutupBg, t)!,
      tutupFg: Color.lerp(tutupFg, other.tutupFg, t)!,
      darurat: Color.lerp(darurat, other.darurat, t)!,
      rute: Color.lerp(rute, other.rute, t)!,
    );
  }
}
