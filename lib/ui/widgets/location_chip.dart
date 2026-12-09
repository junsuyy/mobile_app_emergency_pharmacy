import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Inheritance: stateless pill button displaying active GPS or manual area label.
class LocationChip extends StatelessWidget {
  const LocationChip({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String displayLabel = isLoading ? 'Mencari...' : label;

    return Semantics(
      button: true,
      label: 'Lokasi saat ini: $displayLabel. Ketuk untuk pilih area',
      child: InkWell(
        onTap: isLoading ? null : onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.permukaan2,
                shape: StadiumBorder(side: BorderSide(color: colors.garis)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: colors.hijau,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        displayLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.teks,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: colors.teks2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
