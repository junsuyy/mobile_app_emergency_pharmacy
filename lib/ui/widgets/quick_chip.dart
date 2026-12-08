import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Inheritance: stateless pill chip for one-tap popular medicine shortcuts.
class QuickChip extends StatelessWidget {
  const QuickChip({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: 'Cari $label',
      child: Material(
        color: colors.permukaan2,
        elevation: 0,
        shape: StadiumBorder(side: BorderSide(color: colors.garis)),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                label,
                style: textTheme.bodyLarge?.copyWith(color: colors.teks),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
