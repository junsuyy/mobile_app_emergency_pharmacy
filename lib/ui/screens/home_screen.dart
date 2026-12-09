import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/medicine_search_controller.dart';
import '../../core/app_colors.dart';
import '../../domain/area.dart';
import '../../domain/search_target.dart';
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

  @override
  Widget build(BuildContext context) {
    final AppScope scope = AppScope.of(context);
    final MedicineSearchController searchController =
        scope.medicineSearchController;
    final LocationController locationController = scope.locationController;
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            searchController,
            locationController,
          ]),
          builder: (BuildContext context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'ApotekDarurat',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.teks2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: LocationChip(
                          label: locationController.chipLabel,
                          isLoading: locationController.isRequesting,
                          onTap: () =>
                              _openAreaSheet(isLocationUnavailable: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Cari obat apa?', style: textTheme.headlineMedium),
                  const SizedBox(height: 16),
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
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Obat tidak ada di daftar. Coba nama merek atau zat aktifnya.',
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.teks2,
                          ),
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  const SizedBox(height: 24),
                  Text('Sering dicari', style: textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 12,
                    children: searchController.popularTargets
                        .map(
                          (GenericTarget target) => QuickChip(
                            label: target.group.activeIngredient,
                            onTap: () => _openResults(target),
                          ),
                        )
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    button: true,
                    child: InkWell(
                      onTap: _dialEmergency112,
                      borderRadius: BorderRadius.circular(12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.phone_in_talk_outlined,
                              size: 20,
                              color: colors.darurat,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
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
                          ],
                        ),
                      ),
                    ),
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
