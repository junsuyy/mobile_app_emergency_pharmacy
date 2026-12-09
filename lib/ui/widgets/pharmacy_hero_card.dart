import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/search_result.dart';
import 'pharmacy_row.dart';
import 'status_badge.dart';

/// Inheritance: highlighted top pharmacy card showing distance, status, hours, and stock update time.
class PharmacyHeroCard extends StatelessWidget {
  const PharmacyHeroCard({
    super.key,
    required this.result,
    required this.now,
    required this.onTap,
    this.onCall,
    this.onNavigate,
  });

  final SearchResult result;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback? onCall;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool stackActions = MediaQuery.textScalerOf(context).scale(16) >= 24;

    final Widget callButton = FilledButton.icon(
      onPressed: onCall ?? () {},
      icon: const Icon(Icons.phone_outlined),
      label: const Text('Telepon'),
    );
    final Widget navigateButton = OutlinedButton.icon(
      onPressed: onNavigate ?? () {},
      icon: const Icon(Icons.directions_outlined),
      label: const Text('Navigasi'),
    );

    return Material(
      color: colors.permukaan,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.garis),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                result.isOpen ? 'Terdekat dan buka' : 'Terdekat',
                style: textTheme.labelMedium?.copyWith(
                  color: result.isOpen ? colors.hijau : colors.teks2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                result.pharmacy.name,
                style: textTheme.titleLarge?.copyWith(color: colors.teks),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    formatDistanceKm(result.distanceKm),
                    style: textTheme.titleMedium?.copyWith(color: colors.teks),
                  ),
                  StatusBadge(
                    status: result.stockEntry.status,
                    isOpen: result.isOpen,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${result.pharmacy.openingHours.closingLabel()} · ${_formatUpdatedAt(result.stockEntry.updatedAt, now)}',
                style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
              ),
              const SizedBox(height: 16),
              if (stackActions)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    callButton,
                    const SizedBox(height: 10),
                    navigateButton,
                  ],
                )
              else
                Row(
                  children: <Widget>[
                    Expanded(child: callButton),
                    const SizedBox(width: 12),
                    Expanded(child: navigateButton),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatUpdatedAt(DateTime updatedAt, DateTime reference) {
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
}
