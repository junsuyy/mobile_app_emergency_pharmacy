import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import 'results_screen.dart';

/// Inheritance: extends StatelessWidget to render the home search skeleton screen.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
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
              const SizedBox(height: 12),
              Text(
                'Kerangka awal aplikasi pencari apotek terdekat yang buka dan berstok untuk Anda.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ResultsScreen(),
                      ),
                    );
                  },
                  child: const Text('Buka hasil pencarian'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
