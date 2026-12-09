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
    this.semanticsLabel,
  }) : isPrimary = true;

  const ActionButton.secondary({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.semanticsLabel,
  }) : isPrimary = false;

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isPrimary;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final Widget button = isPrimary
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon),
            label: Text(label),
          );

    if (semanticsLabel == null) {
      return button;
    }
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: semanticsLabel,
      child: button,
    );
  }
}

/// Inheritance: responsive secondary-Telepon and primary-Navigasi action pair.
class PharmacyActionBar extends StatelessWidget {
  const PharmacyActionBar({
    super.key,
    required this.pharmacyName,
    required this.distanceText,
    required this.onCall,
    required this.onNavigate,
  });

  final String pharmacyName;
  final String distanceText;
  final VoidCallback onCall;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    final bool stackActions = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final Widget callButton = ActionButton.secondary(
      label: 'Telepon',
      icon: Icons.phone_outlined,
      semanticsLabel: 'Telepon $pharmacyName',
      onPressed: onCall,
    );
    final Widget navigateButton = ActionButton.primary(
      label: 'Navigasi',
      icon: Icons.directions_outlined,
      semanticsLabel: 'Navigasi ke $pharmacyName, $distanceText',
      onPressed: onNavigate,
    );

    if (stackActions) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          navigateButton,
          const SizedBox(height: 10),
          callButton,
        ],
      );
    }
    return Row(
      children: <Widget>[
        Expanded(child: callButton),
        const SizedBox(width: 12),
        Expanded(child: navigateButton),
      ],
    );
  }
}
