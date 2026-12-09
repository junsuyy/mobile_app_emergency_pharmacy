import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Inheritance: flat notice banner for disclaimers and prescription warnings using theme tokens.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.isWarning = false,
  });

  final String message;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color background = isWarning ? colors.terbatasBg : colors.permukaan2;
    final Color foreground = isWarning ? colors.terbatasFg : colors.teks2;
    final IconData icon = isWarning
        ? Icons.warning_amber_rounded
        : Icons.info_outline;

    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.garis),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
