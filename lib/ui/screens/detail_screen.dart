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

/// Inheritance: displays full pharmacy details, disclaimer, and pinned bottom actions.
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
    final bool stackActions = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final Widget callButton = ActionButton.primary(
      label: 'Telepon',
      icon: Icons.phone_outlined,
      semanticsLabel: 'Telepon ${item.pharmacy.name}',
      onPressed: () => _dialPharmacy(context, item.pharmacy.phone),
    );
    final Widget navigateButton = ActionButton.secondary(
      label: 'Navigasi',
      icon: Icons.directions_outlined,
      semanticsLabel:
          'Navigasi ke ${item.pharmacy.name}, ${formatDistanceKm(item.distanceKm)}',
      onPressed: () => _openNavigation(context, item),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Detail apotek')),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(item.pharmacy.name, style: textTheme.headlineMedium),
                    const SizedBox(height: 12),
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
                    if (item.medicine.warningText != null) ...<Widget>[
                      const SizedBox(height: 16),
                      InfoBanner(
                        message: item.medicine.warningText!,
                        isWarning: true,
                      ),
                    ],
                    const SizedBox(height: 20),
                    _DetailRow(
                      icon: Icons.medication_outlined,
                      label: 'Obat',
                      value:
                          '${item.medicine.brand} (${item.medicine.activeIngredient} ${item.medicine.strength}, ${item.medicine.form})',
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      icon: Icons.near_me_outlined,
                      label: 'Jarak',
                      value: distanceLabel,
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      label: 'Alamat',
                      value: item.pharmacy.address,
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      icon: Icons.schedule_outlined,
                      label: 'Jam buka',
                      value: item.pharmacy.openingHours.closingLabel(),
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      icon: Icons.phone_outlined,
                      label: 'Telepon',
                      value: item.pharmacy.phone,
                    ),
                    const SizedBox(height: 14),
                    _DetailRow(
                      icon: Icons.update_outlined,
                      label: 'Pembaruan stok',
                      value: formatUpdatedAt(item.stockEntry.updatedAt, now),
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
                    const InfoBanner(
                      message:
                          'Stok adalah perkiraan. Telepon apotek untuk memastikan.',
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: stackActions
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        callButton,
                        const SizedBox(height: 10),
                        navigateButton,
                      ],
                    )
                  : Row(
                      children: <Widget>[
                        Expanded(child: callButton),
                        const SizedBox(width: 12),
                        Expanded(child: navigateButton),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inheritance: displays one labeled icon-value row inside pharmacy detail content.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: colors.teks2),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyLarge?.copyWith(color: colors.teks),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
