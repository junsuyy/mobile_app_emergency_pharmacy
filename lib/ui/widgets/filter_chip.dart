import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Inheritance: pill filter chip used for open-now toggle and radius selection.
class ResultsFilterChip extends StatelessWidget {
  const ResultsFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailingIcon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color background = selected ? colors.hijau : colors.permukaan2;
    final Color foreground = selected ? colors.diAtasHijau : colors.teks;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: background,
        elevation: 0,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? colors.hijau : colors.garis),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selected) ...<Widget>[
                    Icon(Icons.check, size: 18, color: foreground),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (trailingIcon != null) ...<Widget>[
                    const SizedBox(width: 4),
                    Icon(trailingIcon, size: 20, color: foreground),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
