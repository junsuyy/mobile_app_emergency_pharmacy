import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/medicine_search_controller.dart';
import '../../core/app_colors.dart';
import '../../domain/area.dart';
import '../../domain/search_target.dart';
import '../../services/app_clock.dart';
import '../widgets/action_button.dart';
import '../widgets/area_sheet.dart';
import '../widgets/location_chip.dart';
import '../widgets/quick_chip.dart';
import '../widgets/search_field.dart';
import '../widgets/suggestion_row.dart';
import 'results_screen.dart';

/// Inheritance: stateful screen connecting Home search and location UI to controllers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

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
    final LocationController locationController =
        AppScope.of(context).locationController;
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

    final LocationController locationController =
        AppScope.of(context).locationController;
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
    final LocationController locationController =
        AppScope.of(context).locationController;
    locationController.clearManualSelectionPrompt();

    final Area? chosen = await AreaSheet.show(
      context,
      selectedArea: locationController.selectedArea,
      isLocationUnavailable: isLocationUnavailable,
    );
    if (chosen != null && mounted) {
      locationController.selectArea(chosen);
    }
  }

  void _openResults(SearchTarget target) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultsScreen(target: target),
      ),
    );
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

  String _formatClockTime(DateTime time) {
    final String hh = time.hour.toString().padLeft(2, '0');
    final String mm = time.minute.toString().padLeft(2, '0');
    return '$hh.$mm';
  }

  Future<void> _openClockSheet() async {
    final AppClock clock = AppScope.of(context).clock;
    if (clock is! SimulatedClock) {
      return;
    }

    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        final double maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.7;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Jam simulasi demo', style: textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  clock.isSimulated
                      ? 'Aktif: ${_formatClockTime(clock.now())}'
                      : 'Aktif: Mengikuti jam HP',
                  style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
                ),
                const SizedBox(height: 16),
                _ClockOptionRow(
                  label: 'Pakai jam HP',
                  selected: !clock.isSimulated,
                  onTap: () {
                    clock.useSystemTime();
                    Navigator.of(sheetContext).pop();
                  },
                ),
                const Divider(height: 1),
                _ClockOptionRow(
                  label: 'Set 01.00 (demo malam)',
                  selected:
                      clock.isSimulated &&
                      clock.now().hour == 1 &&
                      clock.now().minute == 0,
                  onTap: () {
                    clock.setHourMinute(1, 0);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                const Divider(height: 1),
                _ClockOptionRow(
                  label: 'Set 10.00 (demo siang)',
                  selected:
                      clock.isSimulated &&
                      clock.now().hour == 10 &&
                      clock.now().minute == 0,
                  onTap: () {
                    clock.setHourMinute(10, 0);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                const Divider(height: 1),
                _ClockOptionRow(
                  label: 'Pilih jam lain...',
                  selected: false,
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    final TimeOfDay? picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(clock.now()),
                    );
                    if (picked != null && mounted) {
                      setState(() {
                        clock.setHourMinute(picked.hour, picked.minute);
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (mounted) {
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
                    constraints.maxWidth < 340 ||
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
                        Flexible(
                          child: Text(
                            'ApotekDarurat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 18,
                              color: colors.teks,
                            ),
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
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 32).clamp(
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
                                      Expanded(child: brandWidget),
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
                                  Flexible(child: brandWidget),
                                  const Spacer(),
                                  themeButton,
                                  const SizedBox(width: 4),
                                  locationChip,
                                ],
                              ),
                            const SizedBox(height: 28),
                            Text(
                              'Cari obat apa?',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 12),
                            SearchField(
                              controller: _textController,
                              onChanged: searchController.updateQuery,
                              onClear: () {
                                _textController.clear();
                                searchController.clearQuery();
                              },
                            ),
                            if (searchController.loadError != null) ...<Widget>[
                              const SizedBox(height: 16),
                              Text(
                                searchController.loadError!,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colors.darurat,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: searchController.initialize,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                            if (searchController.hasQuery) ...<Widget>[
                              const SizedBox(height: 12),
                              if (searchController.showNotFound)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Text(
                                    'Obat tidak ada di daftar. Coba nama merek atau zat aktifnya.',
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: colors.teks2,
                                    ),
                                  ),
                                )
                              else
                                Column(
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
                                        target: searchController.suggestions[i],
                                        onTap: () => _openResults(
                                          searchController.suggestions[i],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                            ],
                            const SizedBox(height: 28),
                            Text('Sering dicari', style: textTheme.titleMedium),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 10,
                              children: searchController.popularTargets
                                  .map(
                                    (GenericTarget target) => QuickChip(
                                      label: target.group.activeIngredient,
                                      onTap: () => _openResults(target),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Semantics(
                                button: true,
                                child: InkWell(
                                  onTap: _dialEmergency112,
                                  borderRadius: BorderRadius.circular(12),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 48,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Darurat medis? Telepon 112',
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: colors.darurat,
                                          fontWeight: FontWeight.w700,
                                          decoration: TextDecoration.underline,
                                          decorationColor: colors.darurat,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Mode demo: stok simulasi',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.teks2,
                                ),
                              ),
                              if (scope.clock case final SimulatedClock simClock
                                  when simClock.isSimulated) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  'Jam simulasi: ${_formatClockTime(simClock.now())}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.hijau,
                                  ),
                                ),
                              ],
                            ],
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
      width: 20,
      height: 20,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 6,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            width: 20,
            height: 6,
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

/// Inheritance: selectable clock preset row inside the simulated demo time bottom sheet.
class _ClockOptionRow extends StatelessWidget {
  const _ClockOptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.bodyLarge?.copyWith(color: colors.teks),
                  ),
                ),
                if (selected) Icon(Icons.check, size: 24, color: colors.hijau),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
