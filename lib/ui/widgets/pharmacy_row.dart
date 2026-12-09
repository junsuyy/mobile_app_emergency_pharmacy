import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/search_result.dart';
import '../../domain/stock_status.dart';
import 'status_badge.dart';

String formatDistanceKm(double distanceKm) {
  return '${distanceKm.toStringAsFixed(1).replaceAll('.', ',')} km';
}

String formatUpdatedAt(DateTime updatedAt, DateTime reference) {
  final Duration diff = reference.difference(updatedAt);
  if (diff.inMinutes < 1) {
    return 'Stok dicek baru saja';
  }
  if (diff.inHours < 1) {
    return 'Stok dicek ${diff.inMinutes} menit lalu';
  }
  if (diff.inDays < 1) {
    return 'Stok dicek ${diff.inHours} jam lalu';
  }
  return 'Stok dicek ${diff.inDays} hari lalu';
}

/// Inheritance: compact two-line divider-separated row for secondary pharmacy results.
class PharmacyRow extends StatelessWidget {
  const PharmacyRow({
    super.key,
    required this.result,
    required this.now,
    required this.onTap,
  });

  final SearchResult result;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool stackTopRow = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final bool isStale = result.stockEntry.isStale(now);
    final bool needsPrescription = !result.medicine.canHaveSubstitute;
    final String distanceText = formatDistanceKm(result.distanceKm);

    final ({IconData icon, Color color, String word}) statusMeta =
        switch ((result.isOpen, result.stockEntry.status)) {
      (false, _) => (
        icon: Icons.schedule,
        color: colors.tutupFg,
        word: 'Tutup',
      ),
      (true, StockStatus.tersedia) => (
        icon: Icons.check_circle_outline,
        color: colors.tersediaFg,
        word: result.stockEntry.status.label,
      ),
      (true, StockStatus.terbatas || StockStatus.habis) => (
        icon: Icons.warning_amber_rounded,
        color: colors.terbatasFg,
        word: StockStatus.terbatas.label,
      ),
    };

    return Semantics(
      button: true,
      label: '${result.pharmacy.name}, $distanceText, ${statusMeta.word}',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (stackTopRow) ...<Widget>[
                  Text(
                    result.pharmacy.name,
                    style: textTheme.titleMedium?.copyWith(color: colors.teks),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    distanceText,
                    style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                  ),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          result.pharmacy.name,
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.teks,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        distanceText,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.teks2,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(statusMeta.icon, size: 16, color: statusMeta.color),
                        const SizedBox(width: 4),
                        Text(
                          statusMeta.word,
                          style: textTheme.bodyMedium?.copyWith(
                            color: statusMeta.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '· ${result.pharmacy.openingHours.closingLabel()}',
                      style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                    ),
                    if (needsPrescription) const PrescriptionBadge(),
                    if (isStale) const StaleDataBadge(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
