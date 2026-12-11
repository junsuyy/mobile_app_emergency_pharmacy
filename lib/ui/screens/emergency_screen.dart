import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/results_controller.dart';
import '../../core/app_colors.dart';
import '../../domain/coordinate.dart';
import '../../services/app_clock.dart';
import '../widgets/action_button.dart';
import '../widgets/demo_clock_sheet.dart';
import '../widgets/pharmacy_row.dart';

/// Inheritance: dedicated emergency 112, nearest 24h pharmacy, and demo settings tab.
class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  Future<void> _dial(String number) async {
    final bool ok = await AppScope.of(context).actionLauncher.dialPhone(number);
    if (!ok && mounted) {
      showLaunchFailureSnackBar(
        context,
        'Tidak bisa membuka aplikasi telepon di perangkat ini.',
      );
    }
  }

  Future<void> _navigate(Coordinate destination) async {
    final bool ok =
        await AppScope.of(context).actionLauncher.openDirections(destination);
    if (!ok && mounted) {
      showLaunchFailureSnackBar(
        context,
        'Navigasi tidak bisa dibuka. Periksa internet atau aplikasi peta Anda.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppScope scope = AppScope.of(context);
    final LocationController locationController = scope.locationController;
    final ResultsController resultsController = scope.resultsController;
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final AppClock clock = scope.clock;
    final bool isSimulated = clock is SimulatedClock && clock.isSimulated;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            locationController,
            resultsController,
          ]),
          builder: (BuildContext context, _) {
            final Coordinate? origin = locationController.coordinate;
            final List<NearbyPharmacy> pharmacies24h =
                (origin != null && resultsController.isDataLoaded)
                    ? resultsController.nearbyPharmacies(
                        origin: origin,
                        only24Hours: true,
                      )
                    : const <NearbyPharmacy>[];
            final NearbyPharmacy? nearest24h =
                pharmacies24h.isEmpty ? null : pharmacies24h.first;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text('Darurat medis', style: textTheme.titleLarge),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: colors.permukaan,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.darurat, width: 1.5),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Kondisi gawat darurat?',
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.darurat,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ketuk tombol di bawah untuk membuka layar panggilan 112 tanpa menelepon otomatis.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.teks2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        style: ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll<Color>(
                            colors.darurat,
                          ),
                          foregroundColor: WidgetStatePropertyAll<Color>(
                            AppColors.light.permukaan,
                          ),
                        ),
                        onPressed: () => _dial('112'),
                        icon: const Icon(Icons.phone_in_talk_outlined),
                        label: const Text('Telepon 112'),
                      ),
                    ],
                  ),
                ),
                if (nearest24h != null) ...<Widget>[
                  const SizedBox(height: 24),
                  Text('Apotek 24 jam terdekat', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.permukaan,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colors.garis),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          nearest24h.pharmacy.name,
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${formatDistanceKm(nearest24h.distanceKm)} · ${nearest24h.pharmacy.address}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.teks2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        PharmacyActionBar(
                          pharmacyName: nearest24h.pharmacy.name,
                          distanceText: formatDistanceKm(nearest24h.distanceKm),
                          onCall: () => _dial(nearest24h.pharmacy.phone),
                          onNavigate: () =>
                              _navigate(nearest24h.pharmacy.coordinate),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text('Pengaturan tampilan & demo', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: colors.permukaan2,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.garis),
                  ),
                  child: Column(
                    children: <Widget>[
                      _SettingRow(
                        icon: isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        title: 'Tema aplikasi',
                        subtitle: isDark ? 'Mode gelap aktif' : 'Mode terang aktif',
                        onTap: () => scope.onToggleTheme(brightness),
                      ),
                      const Divider(height: 1),
                      _SettingRow(
                        icon: Icons.schedule_outlined,
                        title: 'Jam simulasi demo',
                        subtitle: isSimulated
                            ? 'Aktif pukul ${formatClockTime(clock.now())}'
                            : 'Mengikuti jam HP',
                        onTap: () async {
                          final bool updated =
                              await showDemoClockSheet(context);
                          if (updated && mounted) {
                            setState(() {});
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Aplikasi ini bukan pengganti nasihat medis. Data stok adalah simulasi; telepon apotek untuk memastikan.',
                  style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Inheritance: tappable settings tile inside the Emergency & demo card.
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 22, color: colors.teks),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colors.teks2),
            ],
          ),
        ),
      ),
    );
  }
}
