import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/stock_status.dart';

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
    final TextTheme textTheme = Theme.of(context).textTheme;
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

    return Container(
      decoration: ShapeDecoration(
        color: badge.bg,
        shape: const StadiumBorder(),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(badge.icon, size: 16, color: badge.fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              badge.label,
              style: textTheme.labelMedium?.copyWith(color: badge.fg),
            ),
          ),
        ],
      ),
    );
  }
}
