import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/medicine_search_controller.dart';
import '../../core/app_colors.dart';
import '../../domain/search_target.dart';
import '../widgets/quick_chip.dart';
import '../widgets/search_field.dart';
import '../widgets/suggestion_row.dart';
import 'results_screen.dart';

/// Inheritance: stateful screen connecting Home search UI to MedicineSearchController.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _openResults(SearchTarget target) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultsScreen(target: target),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MedicineSearchController controller =
        AppScope.of(context).medicineSearchController;
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'ApotekDarurat',
                    style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                  ),
                  const SizedBox(height: 24),
                  Text('Cari obat apa?', style: textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  SearchField(
                    controller: _textController,
                    onChanged: controller.updateQuery,
                    onClear: () {
                      _textController.clear();
                      controller.clearQuery();
                    },
                  ),
                  if (controller.loadError != null) ...<Widget>[
                    const SizedBox(height: 16),
                    Text(
                      controller.loadError!,
                      style: textTheme.bodyLarge?.copyWith(color: colors.darurat),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: controller.initialize,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                  if (controller.hasQuery) ...<Widget>[
                    const SizedBox(height: 12),
                    if (controller.showNotFound)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Obat tidak ada di daftar. Coba nama merek atau zat aktifnya.',
                          style: textTheme.bodyLarge?.copyWith(color: colors.teks2),
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < controller.suggestions.length; i++) ...<Widget>[
                            if (i > 0) const Divider(height: 1),
                            SuggestionRow(
                              target: controller.suggestions[i],
                              onTap: () => _openResults(controller.suggestions[i]),
                            ),
                          ],
                        ],
                      ),
                  ],
                  const SizedBox(height: 24),
                  Text('Sering dicari', style: textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 12,
                    children: controller.popularTargets
                        .map(
                          (GenericTarget target) => QuickChip(
                            label: target.group.activeIngredient,
                            onTap: () => _openResults(target),
                          ),
                        )
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 32),
                  // TODO(S6): hubungkan ke ActionLauncher untuk membuka dialer 112.
                  Text(
                    'Darurat medis? Telepon 112',
                    style: textTheme.bodyLarge?.copyWith(color: colors.darurat),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Mode demo: stok simulasi',
                    style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
