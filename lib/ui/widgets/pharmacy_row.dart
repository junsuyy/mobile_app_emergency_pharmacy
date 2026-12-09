import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/search_result.dart';
import 'status_badge.dart';

String formatDistanceKm(double distanceKm) {
  return '${distanceKm.toStringAsFixed(1).replaceAll('.', ',')} km';
}

String formatUpdatedAt(DateTime updatedAt, DateTime reference) {
  final Duration diff = reference.difference(updatedAt);
  if (diff.inMinutes < 1) {
    return 'Diperbarui baru saja';
  }
  if (diff.inHours < 1) {
    return 'Diperbarui ${diff.inMinutes} menit lalu';
  }
  if (diff.inDays < 1) {
    return 'Diperbarui ${diff.inHours} jam lalu';
  }
  return 'Diperbarui ${diff.inDays} hari lalu';
}

/// Inheritance: flat divider-separated list row for secondary pharmacy results without stock update times.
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
    final bool stackStatus = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final bool isStale = result.stockEntry.isStale(now);
    final bool needsPrescription = !result.medicine.canHaveSubstitute;

    final Widget infoColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          result.pharmacy.name,
          style: textTheme.titleMedium?.copyWith(color: colors.teks),
        ),
        const SizedBox(height: 4),
        Text(
          '${formatDistanceKm(result.distanceKm)} · ${result.pharmacy.openingHours.closingLabel()}',
          style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
        ),
        if (needsPrescription || isStale) ...<Widget>[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              if (needsPrescription) const PrescriptionBadge(),
              if (isStale) const StaleDataBadge(),
            ],
          ),
        ],
      ],
    );

    final StatusBadge badge = StatusBadge(
      status: result.stockEntry.status,
      isOpen: result.isOpen,
    );

    final String statusText =
        result.isOpen ? result.stockEntry.status.label : 'Tutup';

    return Semantics(
      button: true,
      label:
          '${result.pharmacy.name}, ${formatDistanceKm(result.distanceKm)}, $statusText',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: stackStatus
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      infoColumn,
                      const SizedBox(height: 8),
                      badge,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(child: infoColumn),
                      const SizedBox(width: 12),
                      badge,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
