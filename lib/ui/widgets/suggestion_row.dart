import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/search_target.dart';

/// Polymorphism: renders a flat suggestion row for either a GenericTarget or BrandTarget.
class SuggestionRow extends StatelessWidget {
  const SuggestionRow({
    super.key,
    required this.target,
    required this.onTap,
  });

  final SearchTarget target;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String subtitle = switch (target) {
      GenericTarget() => 'Semua merek dengan zat aktif ini',
      BrandTarget() => 'Merek tertentu',
    };

    return Semantics(
      button: true,
      label: '${target.label}, $subtitle',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  target.label,
                  style: textTheme.bodyLarge?.copyWith(color: colors.teks),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
