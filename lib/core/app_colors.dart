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
    latar: Color(0xFFF4F7F5),
    permukaan: Color(0xFFFFFFFF),
    permukaan2: Color(0xFFE9EFEB),
    garis: Color(0xFFCAD6CE),
    teks: Color(0xFF15221B),
    teks2: Color(0xFF4B5C52),
    hijau: Color(0xFF0E7A4B),
    diAtasHijau: Color(0xFFFFFFFF),
    tersediaBg: Color(0xFFD9F0E3),
    tersediaFg: Color(0xFF0A5A37),
    terbatasBg: Color(0xFFFDF1D8),
    terbatasFg: Color(0xFF8A4B00),
    tutupBg: Color(0xFFE3E8E5),
    tutupFg: Color(0xFF4B5C52),
    darurat: Color(0xFFB3261E),
    rute: Color(0xFFE0342B),
  );

  static const AppColors dark = AppColors(
    latar: Color(0xFF0E1511),
    permukaan: Color(0xFF17211B),
    permukaan2: Color(0xFF202C25),
    garis: Color(0xFF33433A),
    teks: Color(0xFFDDE8E0),
    teks2: Color(0xFF9FB2A6),
    hijau: Color(0xFF4FD18B),
    diAtasHijau: Color(0xFF07210F),
    tersediaBg: Color(0xFF163826),
    tersediaFg: Color(0xFF8FE3B5),
    terbatasBg: Color(0xFF3A2B0C),
    terbatasFg: Color(0xFFF2C36B),
    tutupBg: Color(0xFF202C25),
    tutupFg: Color(0xFF9FB2A6),
    darurat: Color(0xFFFF8A80),
    rute: Color(0xFFFF6B5E),
  );

  static AppColors of(BuildContext context) {
    final AppColors? tokens = Theme.of(context).extension<AppColors>();
    assert(tokens != null, 'AppColors ThemeExtension is missing from ThemeData.');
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
