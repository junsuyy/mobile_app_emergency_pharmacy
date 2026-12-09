import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/area.dart';

/// Inheritance: bottom sheet listing the 14 Bali manual areas from Area.baliAreas.
class AreaSheet extends StatelessWidget {
  const AreaSheet({
    super.key,
    required this.selectedArea,
    required this.isLocationUnavailable,
  });

  final Area? selectedArea;
  final bool isLocationUnavailable;

  static Future<Area?> show(
    BuildContext context, {
    Area? selectedArea,
    bool isLocationUnavailable = false,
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
      ),
    );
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
            const SizedBox(height: 16),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: Area.baliAreas.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final Area area = Area.baliAreas[index];
                  final bool isSelected = selectedArea?.name == area.name;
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
