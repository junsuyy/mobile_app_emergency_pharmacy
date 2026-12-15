import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Inheritance: compact tonal category tile for one-tap popular medicine shortcuts.
class QuickChip extends StatelessWidget {
  const QuickChip({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.width,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final BorderRadius radius = BorderRadius.circular(8);

    final Widget tile = Semantics(
      button: true,
      label: 'Cari $label',
      child: Material(
        color: colors.permukaan,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colors.garis),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisSize: width == null ? MainAxisSize.min : MainAxisSize.max,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 18, color: colors.hijau),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.teks,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: tile);
    }
    return tile;
  }
}
