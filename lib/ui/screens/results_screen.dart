import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/results_controller.dart';
import '../../controllers/results_state.dart';
import '../../core/app_colors.dart';
import '../../domain/area.dart';
import '../../domain/coordinate.dart';
import '../../domain/medicine.dart';
import '../../domain/search_result.dart';
import '../../domain/search_target.dart';
import '../widgets/action_button.dart';
import '../widgets/area_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chip.dart';
import '../widgets/info_banner.dart';
import '../widgets/pharmacy_hero_card.dart';
import '../widgets/pharmacy_row.dart';
import '../widgets/radius_sheet.dart';
import 'detail_screen.dart';

/// Inheritance: stateful screen displaying ranked pharmacy results, filters, and all special states.
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, this.target});

  final SearchTarget? target;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _initialLoadTriggered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialLoadTriggered) {
      return;
    }
    _initialLoadTriggered = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _triggerSearchIfReady();
      }
    });
  }

  void _triggerSearchIfReady() {
    final SearchTarget? target = widget.target;
    if (target == null) {
      return;
    }
    final AppScope scope = AppScope.of(context);
    scope.resultsController.loadResults(
      target: target,
      origin: scope.locationController.coordinate,
    );
  }

  Future<void> _openRadiusSheet(ResultsController controller) async {
    final int? chosen = await RadiusSheet.show(
      context,
      selectedRadiusKm: controller.radiusKm,
    );
    if (chosen != null && mounted) {
      controller.setRadiusKm(chosen);
    }
  }

  Future<void> _pickAreaFallback(
    LocationController locationController,
    ResultsController resultsController,
  ) async {
    final Area? chosen = await AreaSheet.show(
      context,
      selectedArea: locationController.selectedArea,
      isLocationUnavailable: locationController.coordinate == null,
    );
    if (chosen != null && mounted) {
      locationController.selectArea(chosen);
      final SearchTarget? activeTarget =
          resultsController.target ?? widget.target;
      if (activeTarget != null) {
        await resultsController.loadResults(
          target: activeTarget,
          origin: chosen.coordinate,
        );
      }
    }
  }

  void _openDetail(SearchResult result, DateTime searchedAt) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(
          result: result,
          referenceTime: searchedAt,
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final AppScope scope = AppScope.of(context);
    final ResultsController resultsController = scope.resultsController;
    final LocationController locationController = scope.locationController;
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        resultsController,
        locationController,
      ]),
      builder: (BuildContext context, _) {
        final SearchTarget? activeTarget =
            resultsController.target ?? widget.target;

        return Scaffold(
          appBar: AppBar(
            title: Text(activeTarget?.label ?? 'Hasil pencarian'),
          ),
          body: SafeArea(
            child: activeTarget == null
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Pilih obat terlebih dahulu.',
                      style: textTheme.bodyLarge?.copyWith(color: colors.teks2),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (locationController.coordinate != null) ...<Widget>[
                              Text(
                                _contextSubtitle(
                                  locationController,
                                  resultsController.radiusKm,
                                ),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.teks2,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                ResultsFilterChip(
                                  label: 'Buka sekarang',
                                  selected: resultsController.openNowOnly,
                                  onTap: () => resultsController.setOpenNowOnly(
                                    !resultsController.openNowOnly,
                                  ),
                                ),
                                ResultsFilterChip(
                                  label: '${resultsController.radiusKm} km',
                                  selected: false,
                                  trailingIcon: Icons.keyboard_arrow_down,
                                  onTap: () =>
                                      _openRadiusSheet(resultsController),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: _buildBody(
                          state: resultsController.state,
                          activeTarget: activeTarget,
                          resultsController: resultsController,
                          locationController: locationController,
                          colors: colors,
                          textTheme: textTheme,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required ResultsState state,
    required SearchTarget activeTarget,
    required ResultsController resultsController,
    required LocationController locationController,
    required AppColors colors,
    required TextTheme textTheme,
  }) {
    switch (state) {
      case ResultsLoading():
        return _LoadingSkeleton(colors: colors);
      case ResultsLocationNeeded():
        return _AreaPromptBody(
          message:
              'Lokasi tidak aktif. Pilih area untuk melihat apotek di sekitarnya.',
          onPickArea: () =>
              _pickAreaFallback(locationController, resultsController),
        );
      case ResultsOutsideCoverage():
        return _AreaPromptBody(
          message:
              'Layanan ini baru mencakup Bali. Pilih area untuk melanjutkan.',
          onPickArea: () =>
              _pickAreaFallback(locationController, resultsController),
        );
      case ResultsError(:final String message):
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              InfoBanner(message: message, isWarning: true),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: resultsController.retry,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      case ResultsEmpty():
        return EmptyState(
          state: state,
          onExpandRadius: resultsController.expandToNextRadius,
          onSelectSubstitute: (Medicine medicine) =>
              resultsController.selectSubstitute(medicine),
        );
      case ResultsData(
        :final List<SearchResult> results,
        :final DateTime searchedAt,
      ):
        final SearchResult top = results.first;
        final List<SearchResult> others = results.skip(1).toList();
        final String? prescriptionWarning = _prescriptionWarning(
          activeTarget,
          results,
        );

        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: <Widget>[
            if (prescriptionWarning != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: InfoBanner(
                  message: prescriptionWarning,
                  isWarning: true,
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: PharmacyHeroCard(
                result: top,
                now: searchedAt,
                onTap: () => _openDetail(top, searchedAt),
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
              for (final SearchResult item in others) ...<Widget>[
                PharmacyRow(
                  result: item,
                  now: searchedAt,
                  onTap: () => _openDetail(item, searchedAt),
                ),
                const Divider(height: 1),
              ],
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Stok adalah perkiraan. Telepon apotek untuk memastikan.',
                style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
              ),
            ),
          ],
        );
    }
  }

  String? _prescriptionWarning(
    SearchTarget target,
    List<SearchResult> results,
  ) {
    if (target is BrandTarget && target.medicine.warningText != null) {
      return target.medicine.warningText;
    }
    for (final SearchResult item in results) {
      if (item.medicine.warningText != null) {
        return item.medicine.warningText;
      }
    }
    return null;
  }

  String _contextSubtitle(LocationController locationController, int radiusKm) {
    final String place =
        !locationController.isUsingGps &&
            locationController.selectedArea != null
        ? locationController.selectedArea!.name
        : 'posisi Anda';
    return 'Dekat $place · $radiusKm km';
  }
}

/// Inheritance: displays an area-selection prompt for missing or out-of-coverage location.
class _AreaPromptBody extends StatelessWidget {
  const _AreaPromptBody({
    required this.message,
    required this.onPickArea,
  });

  final String message;
  final VoidCallback onPickArea;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            message,
            style: textTheme.bodyLarge?.copyWith(color: colors.teks),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onPickArea,
            child: const Text('Pilih area'),
          ),
        ],
      ),
    );
  }
}

/// Inheritance: static grey placeholder rows shown while loading without self-running animation.
class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: colors.permukaan2,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < 3; i++) ...<Widget>[
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: colors.permukaan2,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
