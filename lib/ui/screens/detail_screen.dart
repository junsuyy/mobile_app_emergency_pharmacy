import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/results_controller.dart';
import '../../core/app_colors.dart';
import '../../domain/coordinate.dart';
import '../../domain/pharmacy.dart';
import '../../domain/search_result.dart';
import '../../services/action_launcher.dart';
import '../widgets/action_button.dart';
import '../widgets/info_banner.dart';
import '../widgets/pharmacy_map.dart';
import '../widgets/pharmacy_row.dart';
import '../widgets/status_badge.dart';

/// Inheritance: displays full pharmacy details for either a medicine stock match or directory entry.
class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    this.result,
    this.referenceTime,
    this.nearby,
  });

  final SearchResult? result;
  final DateTime? referenceTime;
  final NearbyPharmacy? nearby;

  Future<void> _dialPharmacy(BuildContext context, String phone) async {
    final ActionLauncher launcher = AppScope.of(context).actionLauncher;
    final bool ok = await launcher.dialPhone(phone);
    if (!ok && context.mounted) {
      showLaunchFailureSnackBar(
        context,
        'Tidak bisa membuka aplikasi telepon di perangkat ini.',
      );
    }
  }

  Future<void> _openNavigation(
    BuildContext context,
    Coordinate destination,
  ) async {
    final ActionLauncher launcher = AppScope.of(context).actionLauncher;
    final bool ok = await launcher.openDirections(destination);
    if (!ok && context.mounted) {
      showLaunchFailureSnackBar(
        context,
        'Navigasi tidak bisa dibuka. Periksa internet atau aplikasi peta Anda.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final SearchResult? item = result;
    final NearbyPharmacy? directoryItem = nearby;

    if (item == null && directoryItem == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail apotek')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Data apotek tidak tersedia.',
                  style: textTheme.bodyLarge?.copyWith(color: colors.teks2),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali ke hasil'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final Pharmacy pharmacy = item?.pharmacy ?? directoryItem!.pharmacy;
    final double distanceKm = item?.distanceKm ?? directoryItem!.distanceKm;
    final bool isOpen = item?.isOpen ?? directoryItem!.isOpen;

    final AppScope scope = AppScope.of(context);
    final LocationController locationController = scope.locationController;
    final Coordinate? userCoordinate = locationController.coordinate;
    final bool isManualArea =
        !locationController.isUsingGps && locationController.selectedArea != null;
    final String userLabel = isManualArea
        ? locationController.selectedArea!.name
        : 'Anda';
    final String distanceLabel = isManualArea
        ? '${formatDistanceKm(distanceKm)} dari ${locationController.selectedArea!.name}'
        : '${formatDistanceKm(distanceKm)} dari posisi Anda';

    final DateTime now = referenceTime ?? DateTime.now();
    final bool isStale = item != null && item.stockEntry.isStale(now);
    final bool needsPrescription =
        item != null && !item.medicine.canHaveSubstitute;
    final String distanceText = formatDistanceKm(distanceKm);

    return Scaffold(
      appBar: AppBar(title: Text(pharmacy.name)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (item != null) ...<Widget>[
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                StatusBadge(
                                  status: item.stockEntry.status,
                                  isOpen: isOpen,
                                ),
                                if (needsPrescription)
                                  const PrescriptionBadge(),
                                if (isStale) const StaleDataBadge(),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${item.medicine.brand} (${item.medicine.activeIngredient} ${item.medicine.strength}, ${item.medicine.form})',
                              style: textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatUpdatedAt(item.stockEntry.updatedAt, now),
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.teks2,
                              ),
                            ),
                            if (item.medicine.warningText != null) ...<Widget>[
                              const SizedBox(height: 14),
                              InfoBanner(
                                message: item.medicine.warningText!,
                                isWarning: true,
                              ),
                            ],
                          ] else ...<Widget>[
                            _DirectoryOpenBadge(isOpen: isOpen),
                            const SizedBox(height: 12),
                            Text(
                              'Wilayah ${pharmacy.region}',
                              style: textTheme.titleLarge,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _InfoLine(
                            icon: Icons.near_me_outlined,
                            text: distanceLabel,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          _InfoLine(
                            icon: Icons.schedule_outlined,
                            text: pharmacy.openingHours.closingLabel(),
                            style: textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 8),
                          _InfoLine(
                            icon: Icons.location_on_outlined,
                            text: pharmacy.address,
                            style: textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 8),
                          _InfoLine(
                            icon: Icons.phone_outlined,
                            text: pharmacy.phone,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.teks2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (userCoordinate != null) ...<Widget>[
                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: PharmacyMap(
                          origin: userCoordinate,
                          destination: pharmacy.coordinate,
                          pharmacyName: pharmacy.name,
                          userLabel: userLabel,
                          distanceKm: distanceKm,
                          routeProvider: scope.routeProvider,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Stok adalah perkiraan. Telepon apotek untuk memastikan.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.teks2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: PharmacyActionBar(
                pharmacyName: pharmacy.name,
                distanceText: distanceText,
                onCall: () => _dialPharmacy(context, pharmacy.phone),
                onNavigate: () =>
                    _openNavigation(context, pharmacy.coordinate),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inheritance: compact open/closed pill badge for directory pharmacy details without stock data.
class _DirectoryOpenBadge extends StatelessWidget {
  const _DirectoryOpenBadge({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color bg = isOpen ? colors.tersediaBg : colors.tutupBg;
    final Color fg = isOpen ? colors.tersediaFg : colors.tutupFg;
    final String label = isOpen ? 'Buka sekarang' : 'Tutup';
    final IconData icon = isOpen ? Icons.check_circle_outline : Icons.schedule;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: label,
      child: Container(
        decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 4),
            Text(label, style: textTheme.labelMedium?.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}

/// Inheritance: compact single icon-and-text detail line keeping vertical density clean.
class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.text,
    this.style,
  });

  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: colors.teks2),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}
