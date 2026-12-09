import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/app_rules.dart';

/// Inheritance: bottom sheet allowing the user to pick one search radius step.
class RadiusSheet extends StatelessWidget {
  const RadiusSheet({super.key, required this.selectedRadiusKm});

  final int selectedRadiusKm;

  static Future<int?> show(
    BuildContext context, {
    required int selectedRadiusKm,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => RadiusSheet(selectedRadiusKm: selectedRadiusKm),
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Pilih jarak pencarian', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: AppRules.radiusStepsKm.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
              final int km = AppRules.radiusStepsKm[index];
              final bool isSelected = km == selectedRadiusKm;
              return Semantics(
                button: true,
                selected: isSelected,
                label: 'Dalam $km km',
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(km),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Dalam $km km',
                              style: textTheme.bodyLarge?.copyWith(
                                color: colors.teks,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Icon(Icons.check, size: 24, color: colors.hijau),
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
