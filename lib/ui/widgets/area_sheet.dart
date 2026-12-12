import 'package:material_ui/material_ui.dart';

import '../../controllers/location_controller.dart';
import '../../core/app_colors.dart';
import '../../domain/area.dart';
import 'action_button.dart';

/// Inheritance: bottom sheet listing the 14 Bali manual areas from Area.baliAreas.
class AreaSheet extends StatelessWidget {
  const AreaSheet({
    super.key,
    required this.selectedArea,
    required this.isLocationUnavailable,
    this.isUsingGps = false,
    this.gpsLabel,
    this.onUseGps,
  });

  final Area? selectedArea;
  final bool isLocationUnavailable;
  final bool isUsingGps;
  final String? gpsLabel;
  final VoidCallback? onUseGps;

  static Future<Area?> show(
    BuildContext context, {
    Area? selectedArea,
    bool isLocationUnavailable = false,
    bool isUsingGps = false,
    String? gpsLabel,
    VoidCallback? onUseGps,
  }) {
    return showModalBottomSheet<Area>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AreaSheet(
        selectedArea: selectedArea,
        isLocationUnavailable: isLocationUnavailable,
        isUsingGps: isUsingGps,
        gpsLabel: gpsLabel,
        onUseGps: onUseGps,
      ),
    );
  }

  static Future<bool> pickLocation(
    BuildContext context, {
    required LocationController locationController,
    required bool isLocationUnavailable,
  }) async {
    bool useGps = false;
    final Area? chosen = await show(
      context,
      selectedArea: locationController.selectedArea,
      isLocationUnavailable: isLocationUnavailable,
      isUsingGps: locationController.isUsingGps,
      gpsLabel: locationController.gpsLabel,
      onUseGps: () => useGps = true,
    );
    if (!context.mounted) {
      return false;
    }
    if (useGps) {
      final bool ok = await locationController.requestGpsLocation();
      if (!ok && context.mounted) {
        showLaunchFailureSnackBar(
          context,
          'GPS tidak aktif atau izin lokasi ditolak. Pilih area di Bali.',
        );
      }
      return ok;
    }
    if (chosen != null) {
      locationController.selectArea(chosen);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Pilih area', style: textTheme.titleLarge),
            if (isLocationUnavailable) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Lokasi tidak aktif. Pilih area untuk melihat apotek di sekitarnya.',
                style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
              ),
            ],
            const SizedBox(height: 12),
            if (onUseGps != null) ...<Widget>[
              Semantics(
                button: true,
                selected: isUsingGps,
                child: InkWell(
                  onTap: () {
                    onUseGps!();
                    Navigator.of(context).pop();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.my_location, size: 20, color: colors.hijau),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Gunakan lokasi GPS saat ini',
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: colors.teks,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (isUsingGps && gpsLabel != null)
                                  Text(
                                    'Aktif: $gpsLabel',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.teks2,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (isUsingGps)
                            Icon(Icons.check, size: 24, color: colors.hijau),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
            ],
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: Area.baliAreas.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final Area area = Area.baliAreas[index];
                  final bool isSelected =
                      !isUsingGps && selectedArea?.name == area.name;
                  return Semantics(
                    button: true,
                    selected: isSelected,
                    label: 'Pilih area ${area.name}',
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(area),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  area.name,
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: colors.teks,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check,
                                  size: 24,
                                  color: colors.hijau,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
