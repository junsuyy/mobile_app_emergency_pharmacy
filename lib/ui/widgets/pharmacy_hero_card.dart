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
    final bool isStale = result.stockEntry.isStale(now);
    final bool needsPrescription = !result.medicine.canHaveSubstitute;
    final String distanceText = formatDistanceKm(result.distanceKm);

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
              const SizedBox(height: 8),
              Text(
                distanceText,
                style: textTheme.displaySmall?.copyWith(color: colors.teks),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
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
                result.pharmacy.openingHours.closingLabel(),
                style: textTheme.bodyLarge?.copyWith(color: colors.teks),
              ),
              const SizedBox(height: 2),
              Text(
                formatUpdatedAt(result.stockEntry.updatedAt, now),
                style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
              ),
              const SizedBox(height: 16),
              PharmacyActionBar(
                pharmacyName: result.pharmacy.name,
                distanceText: distanceText,
                onCall: onCall ?? () {},
                onNavigate: onNavigate ?? () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
