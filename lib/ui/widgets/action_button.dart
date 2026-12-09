import 'package:material_ui/material_ui.dart';

void showLaunchFailureSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Inheritance: standardized 56dp-minimum action button for primary and secondary CTAs.
class ActionButton extends StatelessWidget {
  const ActionButton.primary({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  }) : isPrimary = true;

  const ActionButton.secondary({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  }) : isPrimary = false;

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
