import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/search_target.dart';
import 'detail_screen.dart';

/// Inheritance: extends StatelessWidget to render the pharmacy results skeleton screen.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, this.target});

  final SearchTarget? target;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(target?.label ?? 'Hasil pencarian')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Daftar apotek berstok', style: textTheme.titleLarge),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.permukaan,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.garis),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Kartu apotek teratas', style: textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Kerangka daftar hasil pencarian.',
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DetailScreen(),
                            ),
                          );
                        },
                        child: const Text('Buka detail apotek'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali ke beranda'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
