import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../core/app_colors.dart';
import '../../domain/coordinate.dart';
import '../../domain/search_result.dart';
import '../../services/action_launcher.dart';
import '../widgets/action_button.dart';
import '../widgets/info_banner.dart';
import '../widgets/pharmacy_map.dart';
import '../widgets/pharmacy_row.dart';
import '../widgets/status_badge.dart';

/// Inheritance: displays full pharmacy details, map preview, disclaimer, and pinned bottom actions.
class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    this.result,
    this.referenceTime,
  });

  final SearchResult? result;
  final DateTime? referenceTime;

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

  Future<void> _openNavigation(BuildContext context, SearchResult item) async {
    final ActionLauncher launcher = AppScope.of(context).actionLauncher;
    final bool ok = await launcher.openDirections(item.pharmacy.coordinate);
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

    if (item == null) {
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

    final AppScope scope = AppScope.of(context);
    final LocationController locationController = scope.locationController;
    final Coordinate? userCoordinate = locationController.coordinate;
    final bool isManualArea =
        !locationController.isUsingGps && locationController.selectedArea != null;
    final String userLabel = isManualArea
        ? locationController.selectedArea!.name
        : 'Anda';
    final String distanceLabel = isManualArea
        ? '${formatDistanceKm(item.distanceKm)} dari ${locationController.selectedArea!.name}'
        : '${formatDistanceKm(item.distanceKm)} dari posisi Anda';

    final DateTime now = referenceTime ?? DateTime.now();
    final bool isStale = item.stockEntry.isStale(now);
    final bool needsPrescription = !item.medicine.canHaveSubstitute;
    final String distanceText = formatDistanceKm(item.distanceKm);

    return Scaffold(
      appBar: AppBar(title: Text(item.pharmacy.name)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        StatusBadge(
                          status: item.stockEntry.status,
                          isOpen: item.isOpen,
                        ),
                        if (needsPrescription) const PrescriptionBadge(),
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
                      style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                    ),
                    if (item.medicine.warningText != null) ...<Widget>[
                      const SizedBox(height: 16),
                      InfoBanner(
                        message: item.medicine.warningText!,
                        isWarning: true,
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(distanceLabel, style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      item.pharmacy.openingHours.closingLabel(),
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.pharmacy.address,
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.pharmacy.phone,
                      style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                    ),
                    if (userCoordinate != null) ...<Widget>[
                      const SizedBox(height: 20),
                      PharmacyMap(
                        origin: userCoordinate,
                        destination: item.pharmacy.coordinate,
                        pharmacyName: item.pharmacy.name,
                        userLabel: userLabel,
                        distanceKm: item.distanceKm,
                        routeProvider: scope.routeProvider,
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      'Stok adalah perkiraan. Telepon apotek untuk memastikan.',
                      style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: PharmacyActionBar(
                pharmacyName: item.pharmacy.name,
                distanceText: distanceText,
                onCall: () => _dialPharmacy(context, item.pharmacy.phone),
                onNavigate: () => _openNavigation(context, item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
