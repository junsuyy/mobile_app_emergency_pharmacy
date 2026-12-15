import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/medicine_search_controller.dart';
import '../../core/app_colors.dart';
import '../../domain/search_target.dart';
import '../../services/app_clock.dart';
import '../widgets/action_button.dart';
import '../widgets/area_sheet.dart';
import '../widgets/demo_clock_sheet.dart';
import '../widgets/location_chip.dart';
import '../widgets/quick_chip.dart';
import '../widgets/search_field.dart';
import '../widgets/suggestion_row.dart';
import 'pharmacies_screen.dart';
import 'results_screen.dart';

/// Inheritance: stateful screen connecting Home search and location UI to controllers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenPharmaciesTab});

  final VoidCallback? onOpenPharmaciesTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _promptScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_promptScheduled) {
      return;
    }
    _promptScheduled = true;
    final LocationController locationController = AppScope.of(context)
        .locationController;
    if (locationController.markInitialPromptShown()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showLocationRationale();
        }
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _showLocationRationale() async {
    final bool? allowLocation = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          content: const Text(
            'Izinkan lokasi supaya kami bisa mencari apotek terdekat dari posisi Anda.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Pilih area sendiri'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Izinkan'),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    final LocationController locationController = AppScope.of(context)
        .locationController;
    if (allowLocation == true) {
      final bool ok = await locationController.requestGpsLocation();
      if (!ok && mounted) {
        await _openAreaSheet(isLocationUnavailable: true);
      }
      return;
    }

    await _openAreaSheet(isLocationUnavailable: false);
  }

  Future<void> _openAreaSheet({required bool isLocationUnavailable}) async {
    final LocationController locationController = AppScope.of(context)
        .locationController;
    locationController.clearManualSelectionPrompt();

    await AreaSheet.pickLocation(
      context,
      locationController: locationController,
      isLocationUnavailable: isLocationUnavailable,
    );
  }

  void _openResults(SearchTarget target) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ResultsScreen(target: target)),
    );
  }

  void _openPharmaciesShortcut() {
    if (widget.onOpenPharmaciesTab != null) {
      widget.onOpenPharmaciesTab!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PharmaciesScreen()),
    );
  }

  IconData _iconForIngredient(String ingredient) {
    final String lower = ingredient.toLowerCase();
    if (lower.contains('paracetamol')) {
      return Icons.thermostat_outlined;
    }
    if (lower.contains('ibuprofen')) {
      return Icons.healing_outlined;
    }
    if (lower.contains('antasida') || lower.contains('maag')) {
      return Icons.medical_services_outlined;
    }
    if (lower.contains('oralit') || lower.contains('diare')) {
      return Icons.water_drop_outlined;
    }
    if (lower.contains('batuk')) {
      return Icons.air_outlined;
    }
    if (lower.contains('flu')) {
      return Icons.sick_outlined;
    }
    return Icons.medication_outlined;
  }

  Future<void> _dialEmergency112() async {
    final bool ok = await AppScope.of(context).actionLauncher.dialPhone('112');
    if (!ok && mounted) {
      showLaunchFailureSnackBar(
        context,
        'Tidak bisa membuka aplikasi telepon di perangkat ini.',
      );
    }
  }

  Future<void> _openClockSheet() async {
    final bool changed = await showDemoClockSheet(context);
    if (changed && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppScope scope = AppScope.of(context);
    final MedicineSearchController searchController =
        scope.medicineSearchController;
    final LocationController locationController = scope.locationController;
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Brightness currentBrightness = Theme.of(context).brightness;
    final bool isDark = currentBrightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            searchController,
            locationController,
          ]),
          builder: (BuildContext context, _) {
            return LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool wrapTopBar =
                    constraints.maxWidth < 360 ||
                    MediaQuery.textScalerOf(context).scale(16) >= 24;
                final Widget brandWidget = GestureDetector(
                  onLongPress: _openClockSheet,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _BrandCross(color: colors.hijau),
                        const SizedBox(width: 8),
                        Text(
                          'ApotekDarurat',
                          maxLines: 1,
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            color: colors.teks,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
                final Widget themeButton = IconButton(
                  onPressed: () => scope.onToggleTheme(currentBrightness),
                  tooltip: isDark
                      ? 'Ganti ke mode terang'
                      : 'Ganti ke mode gelap',
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    color: colors.teks,
                  ),
                );
                final Widget locationChip = LocationChip(
                  label: locationController.chipLabel,
                  isLoading: locationController.isRequesting,
                  onTap: () => _openAreaSheet(isLocationUnavailable: false),
                );

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 24).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (wrapTopBar)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: brandWidget,
                                          ),
                                        ),
                                      ),
                                      themeButton,
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  locationChip,
                                ],
                              )
                            else
                              Row(
                                children: <Widget>[
                                  brandWidget,
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: <Widget>[
                                        themeButton,
                                        const SizedBox(width: 4),
                                        Flexible(child: locationChip),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 12),
                            Text(
                              'Cari obat apa?',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 10),
                            SearchField(
                              controller: _textController,
                              onChanged: searchController.updateQuery,
                              onClear: () {
                                _textController.clear();
                                searchController.clearQuery();
                              },
                            ),
                            if (searchController.loadError != null) ...<Widget>[
                              const SizedBox(height: 12),
                              Text(
                                searchController.loadError!,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colors.darurat,
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton(
                                onPressed: searchController.initialize,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                            if (searchController.hasQuery) ...<Widget>[
                              const SizedBox(height: 8),
                              if (searchController.showNotFound)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    'Obat tidak ada di daftar. Coba nama merek atau zat aktifnya.',
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: colors.teks2,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  decoration: BoxDecoration(
                                    color: colors.permukaan,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: colors.garis),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      for (
                                        int i = 0;
                                        i < searchController.suggestions.length;
                                        i++
                                      ) ...<Widget>[
                                        if (i > 0) const Divider(height: 1),
                                        SuggestionRow(
                                          target:
                                              searchController.suggestions[i],
                                          onTap: () => _openResults(
                                            searchController.suggestions[i],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                            ],
                            if (!searchController.hasQuery) ...<Widget>[
                              const SizedBox(height: 14),
                              Material(
                                color: colors.hijau,
                                elevation: 0,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  onTap: _openPharmaciesShortcut,
                                  borderRadius: BorderRadius.circular(14),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                'Apotek buka terdekat sekarang',
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                      color: colors.diAtasHijau,
                                                    ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Lihat apotek buka & 24 jam sekitar Anda',
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      color: colors.diAtasHijau,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Icon(
                                          Icons.arrow_forward,
                                          color: colors.diAtasHijau,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Text('Sering dicari', style: textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Builder(
                              builder: (BuildContext context) {
                                final double contentWidth =
                                    (constraints.maxWidth - 32).clamp(
                                      120.0,
                                      double.infinity,
                                    );
                                final bool singleColumn =
                                    contentWidth < 360 &&
                                    MediaQuery.textScalerOf(context).scale(16) >=
                                        24;
                                final double tileWidth = singleColumn
                                    ? contentWidth
                                    : (contentWidth - 8) / 2;
                                return Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: searchController.popularTargets
                                      .map(
                                        (GenericTarget target) => QuickChip(
                                          label: target.group.activeIngredient,
                                          icon: _iconForIngredient(
                                            target.group.activeIngredient,
                                          ),
                                          width: tileWidth,
                                          onTap: () => _openResults(target),
                                        ),
                                      )
                                      .toList(growable: false),
                                );
                              },
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.only(top: 12),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: colors.garis),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Semantics(
                                  button: true,
                                  child: InkWell(
                                    onTap: _dialEmergency112,
                                    borderRadius: BorderRadius.circular(8),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: 48,
                                      ),
                                      child: Row(
                                        children: <Widget>[
                                          Icon(
                                            Icons.emergency_outlined,
                                            size: 18,
                                            color: colors.darurat,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Darurat medis? Telepon 112',
                                              style: textTheme.bodyLarge
                                                  ?.copyWith(
                                                    color: colors.darurat,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right,
                                            size: 20,
                                            color: colors.darurat,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Mode demo: stok simulasi',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.teks2,
                                  ),
                                ),
                                if (scope.clock
                                    case final SimulatedClock simClock
                                    when simClock.isSimulated) ...<Widget>[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Jam simulasi: ${formatClockTime(simClock.now())}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.hijau,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Inheritance: small medical cross brand emblem matching the Android launch icon.
class _BrandCross extends StatelessWidget {
  const _BrandCross({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 7,
            height: 22,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            width: 22,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
