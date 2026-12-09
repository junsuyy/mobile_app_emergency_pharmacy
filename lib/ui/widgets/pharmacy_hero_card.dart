import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/search_result.dart';
import 'action_button.dart';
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
    final bool isStale = result.stockEntry.isStale(now);
    final bool needsPrescription = !result.medicine.canHaveSubstitute;

    final Widget callButton = ActionButton.primary(
      label: 'Telepon',
      icon: Icons.phone_outlined,
      semanticsLabel: 'Telepon ${result.pharmacy.name}',
      onPressed: onCall ?? () {},
    );
    final Widget navigateButton = ActionButton.secondary(
      label: 'Navigasi',
      icon: Icons.directions_outlined,
      semanticsLabel:
          'Navigasi ke ${result.pharmacy.name}, ${formatDistanceKm(result.distanceKm)}',
      onPressed: onNavigate ?? () {},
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
                  if (needsPrescription) const PrescriptionBadge(),
                  if (isStale) const StaleDataBadge(),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${result.pharmacy.openingHours.closingLabel()} · ${formatUpdatedAt(result.stockEntry.updatedAt, now)}',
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
}
