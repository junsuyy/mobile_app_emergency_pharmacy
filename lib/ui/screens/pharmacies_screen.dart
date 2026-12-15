import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/results_controller.dart';
import '../../core/app_colors.dart';
import '../../core/app_rules.dart';
import '../../domain/coordinate.dart';
import '../widgets/action_button.dart';
import '../widgets/area_sheet.dart';
import '../widgets/filter_chip.dart';
import '../widgets/location_chip.dart';
import '../widgets/pharmacy_row.dart';
import '../widgets/radius_sheet.dart';
import 'detail_screen.dart';

/// Inheritance: directory tab listing nearby pharmacies with open-now, 24h, and radius filters.
class PharmaciesScreen extends StatefulWidget {
  const PharmaciesScreen({super.key});

  @override
  State<PharmaciesScreen> createState() => _PharmaciesScreenState();
}

class _PharmaciesScreenState extends State<PharmaciesScreen> {
  bool _openNowOnly = true;
  bool _only24Hours = false;
  int _radiusKm = AppRules.radiusStepsKm[1];
  bool _loadRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadRequested) {
      return;
    }
    _loadRequested = true;
    AppScope.of(context).resultsController.ensureDataLoaded();
  }

  Future<void> _openAreaSheet(LocationController locationController) async {
    await AreaSheet.pickLocation(
      context,
      locationController: locationController,
      isLocationUnavailable: locationController.coordinate == null,
    );
  }

  Future<void> _openRadiusSheet() async {
    final int? chosen = await RadiusSheet.show(
      context,
      selectedRadiusKm: _radiusKm,
    );
    if (chosen != null && mounted) {
      setState(() {
        _radiusKm = chosen;
      });
    }
  }

  Future<void> _dialPharmacy(String phone) async {
    final bool ok = await AppScope.of(context).actionLauncher.dialPhone(phone);
    if (!ok && mounted) {
      showLaunchFailureSnackBar(
        context,
        'Tidak bisa membuka aplikasi telepon di perangkat ini.',
      );
    }
  }

  Future<void> _openNavigation(Coordinate coordinate) async {
    final bool ok =
        await AppScope.of(context).actionLauncher.openDirections(coordinate);
    if (!ok && mounted) {
      showLaunchFailureSnackBar(
        context,
        'Navigasi tidak bisa dibuka. Periksa internet atau aplikasi peta Anda.',
      );
    }
  }

  void _openDetail(NearbyPharmacy entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetailScreen(nearby: entry)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppScope scope = AppScope.of(context);
    final LocationController locationController = scope.locationController;
    final ResultsController resultsController = scope.resultsController;
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            locationController,
            resultsController,
          ]),
          builder: (BuildContext context, _) {
            final Coordinate? origin = locationController.coordinate;
            final bool wrapHeader =
                MediaQuery.sizeOf(context).width < 340 ||
                MediaQuery.textScalerOf(context).scale(16) >= 24;

            final Widget titleWidget = Text(
              'Apotek sekitar',
              style: textTheme.titleLarge,
            );
            final Widget locationWidget = LocationChip(
              label: locationController.chipLabel,
              isLoading: locationController.isRequesting,
              onTap: () => _openAreaSheet(locationController),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: wrapHeader
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            titleWidget,
                            const SizedBox(height: 8),
                            locationWidget,
                          ],
                        )
                      : Row(
                          children: <Widget>[
                            Expanded(child: titleWidget),
                            const SizedBox(width: 8),
                            locationWidget,
                          ],
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ResultsFilterChip(
                        label: 'Buka sekarang',
                        selected: _openNowOnly,
                        onTap: () {
                          setState(() {
                            _openNowOnly = !_openNowOnly;
                          });
                        },
                      ),
                      ResultsFilterChip(
                        label: '24 jam',
                        selected: _only24Hours,
                        onTap: () {
                          setState(() {
                            _only24Hours = !_only24Hours;
                          });
                        },
                      ),
                      ResultsFilterChip(
                        label: '$_radiusKm km',
                        selected: false,
                        trailingIcon: Icons.keyboard_arrow_down,
                        onTap: _openRadiusSheet,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: _buildListBody(
                    origin: origin,
                    locationController: locationController,
                    resultsController: resultsController,
                    colors: colors,
                    textTheme: textTheme,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildListBody({
    required Coordinate? origin,
    required LocationController locationController,
    required ResultsController resultsController,
    required AppColors colors,
    required TextTheme textTheme,
  }) {
    if (origin == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Pilih lokasi atau area untuk melihat apotek di sekitarnya.',
              style: textTheme.bodyLarge?.copyWith(color: colors.teks2),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _openAreaSheet(locationController),
              child: const Text('Pilih area'),
            ),
          ],
        ),
      );
    }

    if (!AppRules.isWithinBali(origin.lat, origin.lng)) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Layanan ini baru mencakup Bali. Pilih area untuk melanjutkan.',
              style: textTheme.bodyLarge?.copyWith(color: colors.teks),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _openAreaSheet(locationController),
              child: const Text('Pilih area'),
            ),
          ],
        ),
      );
    }

    if (!resultsController.isDataLoaded) {
      final String? error = resultsController.directoryLoadError;
      if (error != null) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                error,
                style: textTheme.bodyLarge?.copyWith(color: colors.darurat),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: resultsController.ensureDataLoaded,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Memuat daftar apotek...',
          style: textTheme.bodyLarge?.copyWith(color: colors.teks2),
        ),
      );
    }

    final List<NearbyPharmacy> entries = resultsController.nearbyPharmacies(
      origin: origin,
      radiusKm: _radiusKm,
      openNowOnly: _openNowOnly,
      only24Hours: _only24Hours,
    );

    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Belum ada apotek sesuai filter dalam $_radiusKm km.',
              style: textTheme.bodyLarge?.copyWith(color: colors.teks2),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _openNowOnly = false;
                  _only24Hours = false;
                  _radiusKm = AppRules.radiusStepsKm.last;
                });
              },
              child: const Text('Tampilkan semua dalam 50 km'),
            ),
          ],
        ),
      );
    }

    final NearbyPharmacy top = entries.first;
    final List<NearbyPharmacy> others = entries.skip(1).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: _DirectoryHeroCard(
            entry: top,
            onTap: () => _openDetail(top),
            onCall: () => _dialPharmacy(top.pharmacy.phone),
            onNavigate: () => _openNavigation(top.pharmacy.coordinate),
          ),
        ),
        if (others.isNotEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              'Apotek lainnya',
              style: textTheme.titleMedium?.copyWith(color: colors.teks2),
            ),
          ),
          const Divider(height: 1),
          for (final NearbyPharmacy item in others) ...<Widget>[
            _DirectoryRow(entry: item, onTap: () => _openDetail(item)),
            const Divider(height: 1),
          ],
        ],
      ],
    );
  }
}

/// Inheritance: highlighted nearest pharmacy card in the Apotek directory tab.
class _DirectoryHeroCard extends StatelessWidget {
  const _DirectoryHeroCard({
    required this.entry,
    required this.onTap,
    required this.onCall,
    required this.onNavigate,
  });

  final NearbyPharmacy entry;
  final VoidCallback onTap;
  final VoidCallback onCall;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String distanceText = formatDistanceKm(entry.distanceKm);

    return Material(
      color: colors.permukaan,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.garis),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      entry.isOpen ? 'Terdekat dan buka' : 'Terdekat',
                      style: textTheme.labelMedium?.copyWith(
                        color: entry.isOpen ? colors.hijau : colors.teks2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: ShapeDecoration(
                      color: entry.isOpen ? colors.tersediaBg : colors.tutupBg,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      entry.isOpen ? 'Buka' : 'Tutup',
                      style: textTheme.labelMedium?.copyWith(
                        color:
                            entry.isOpen ? colors.tersediaFg : colors.tutupFg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(entry.pharmacy.name, style: textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(distanceText, style: textTheme.displaySmall),
              const SizedBox(height: 6),
              Text(
                '${entry.pharmacy.openingHours.closingLabel()} · ${entry.pharmacy.address}',
                style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
              ),
              const SizedBox(height: 16),
              PharmacyActionBar(
                pharmacyName: entry.pharmacy.name,
                distanceText: distanceText,
                onCall: onCall,
                onNavigate: onNavigate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Inheritance: compact two-line directory row without stock assumptions.
class _DirectoryRow extends StatelessWidget {
  const _DirectoryRow({required this.entry, required this.onTap});

  final NearbyPharmacy entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String distanceText = formatDistanceKm(entry.distanceKm);
    final Color statusColor = entry.isOpen ? colors.tersediaFg : colors.tutupFg;
    final String statusWord = entry.isOpen ? 'Buka' : 'Tutup';
    final IconData statusIcon =
        entry.isOpen ? Icons.check_circle_outline : Icons.schedule;

    return Semantics(
      button: true,
      label: '${entry.pharmacy.name}, $distanceText, $statusWord',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        entry.pharmacy.name,
                        style: textTheme.titleMedium?.copyWith(
                          color: colors.teks,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      distanceText,
                      style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(statusIcon, size: 16, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          statusWord,
                          style: textTheme.bodyMedium?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '· ${entry.pharmacy.openingHours.closingLabel()} · ${entry.pharmacy.region}',
                      style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
