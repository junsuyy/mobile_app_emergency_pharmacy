import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// Inheritance: extends StatelessWidget to render the pharmacy detail skeleton screen.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail apotek')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Info lengkap apotek', style: textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Text(
                        'Kerangka layar detail untuk alamat, jam buka, dan tombol aksi Anda.',
                        style: textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Stok adalah perkiraan. Telepon apotek untuk memastikan.',
                        style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali ke hasil'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
