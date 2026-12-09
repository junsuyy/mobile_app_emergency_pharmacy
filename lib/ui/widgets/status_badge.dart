import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/stock_status.dart';

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.label,
  });

  final Color background;
  final Color foreground;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: label,
      child: Container(
        decoration: ShapeDecoration(
          color: background,
          shape: const StadiumBorder(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: textTheme.labelMedium?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inheritance: displays stock or closed status with icon, label, and semantic color tokens.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    required this.isOpen,
  });

  final StockStatus status;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final ({Color bg, Color fg, IconData icon, String label}) badge =
        switch ((isOpen, status)) {
      (false, _) => (
        bg: colors.tutupBg,
        fg: colors.tutupFg,
        icon: Icons.schedule,
        label: 'Tutup',
      ),
      (true, StockStatus.tersedia) => (
        bg: colors.tersediaBg,
        fg: colors.tersediaFg,
        icon: Icons.check_circle_outline,
        label: status.label,
      ),
      (true, StockStatus.terbatas || StockStatus.habis) => (
        bg: colors.terbatasBg,
        fg: colors.terbatasFg,
        icon: Icons.warning_amber_rounded,
        label: StockStatus.terbatas.label,
      ),
    };

    return _PillBadge(
      background: badge.bg,
      foreground: badge.fg,
      icon: badge.icon,
      label: badge.label,
    );
  }
}

/// Inheritance: displays prescription-required badge using caution theme tokens.
class PrescriptionBadge extends StatelessWidget {
  const PrescriptionBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return _PillBadge(
      background: colors.terbatasBg,
      foreground: colors.terbatasFg,
      icon: Icons.medical_information_outlined,
      label: 'Perlu resep',
    );
  }
}

/// Inheritance: displays tutup-styled stale data badge for stock older than 24 hours.
class StaleDataBadge extends StatelessWidget {
  const StaleDataBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return _PillBadge(
      background: colors.tutupBg,
      foreground: colors.tutupFg,
      icon: Icons.history,
      label: 'Data lama, hubungi apotek',
    );
  }
}
