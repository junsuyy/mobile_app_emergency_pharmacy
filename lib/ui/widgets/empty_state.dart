import 'package:material_ui/material_ui.dart';

import '../../controllers/results_state.dart';
import '../../core/app_colors.dart';
import '../../domain/medicine.dart';
import 'info_banner.dart';

/// Inheritance: stateful empty-result view offering radius expansion and same-group OTC substitutes.
class EmptyState extends StatefulWidget {
  const EmptyState({
    super.key,
    required this.state,
    required this.onExpandRadius,
    required this.onSelectSubstitute,
  });

  final ResultsEmpty state;
  final VoidCallback onExpandRadius;
  final ValueChanged<Medicine> onSelectSubstitute;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState> {
  bool _showSubstitutes = false;

  @override
  void didUpdateWidget(EmptyState oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.targetLabel != widget.state.targetLabel ||
        oldWidget.state.radiusKm != widget.state.radiusKm) {
      _showSubstitutes = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ResultsEmpty state = widget.state;
    final String openPrefix = state.openNowOnly ? 'buka ' : '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Tidak ada apotek ${openPrefix}yang punya ${state.targetLabel} dalam ${state.radiusKm} km.',
            style: textTheme.bodyLarge?.copyWith(color: colors.teks),
          ),
          const SizedBox(height: 16),
          if (state.nextRadiusKm != null) ...<Widget>[
            FilledButton(
              onPressed: widget.onExpandRadius,
              child: Text('Cari sampai ${state.nextRadiusKm} km'),
            ),
            const SizedBox(height: 12),
          ],
          if (state.substitutes.isNotEmpty) ...<Widget>[
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _showSubstitutes = !_showSubstitutes;
                });
              },
              child: const Text('Lihat obat pengganti'),
            ),
            if (_showSubstitutes) ...<Widget>[
              const SizedBox(height: 20),
              Text(
                'Obat pengganti dengan zat aktif sama',
                style: textTheme.titleMedium?.copyWith(color: colors.teks),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              for (final Medicine medicine in state.substitutes) ...<Widget>[
                InkWell(
                  onTap: () => widget.onSelectSubstitute(medicine),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  medicine.brand,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: colors.teks,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${medicine.activeIngredient} ${medicine.strength} (${medicine.form})',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.teks2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: colors.teks2),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
              ],
            ],
          ] else ...<Widget>[
            const SizedBox(height: 4),
            const InfoBanner(
              message:
                  'Tidak ada obat pengganti di sekitar. Telepon apotek 24 jam atau hubungi 112 bila gawat.',
            ),
          ],
        ],
      ),
    );
  }
}
