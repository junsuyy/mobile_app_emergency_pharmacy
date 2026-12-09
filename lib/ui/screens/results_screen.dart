import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../controllers/location_controller.dart';
import '../../controllers/results_controller.dart';
import '../../controllers/results_state.dart';
import '../../core/app_colors.dart';
import '../../domain/area.dart';
import '../../domain/coordinate.dart';
import '../../domain/search_result.dart';
import '../../domain/search_target.dart';
import '../widgets/action_button.dart';
import '../widgets/area_sheet.dart';
import '../widgets/filter_chip.dart';
import '../widgets/pharmacy_hero_card.dart';
import '../widgets/pharmacy_row.dart';
import '../widgets/radius_sheet.dart';
import 'detail_screen.dart';

/// Inheritance: stateful screen displaying ranked in-stock pharmacy results and filters.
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
    final AppScope scope = AppScope.of(context);
    final Coordinate? origin = scope.locationController.coordinate;
    if (target != null && origin != null) {
      scope.resultsController.loadResults(target: target, origin: origin);
    }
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
      isLocationUnavailable: true,
    );
    if (chosen != null && mounted) {
      locationController.selectArea(chosen);
      final SearchTarget? target = widget.target;
      if (target != null) {
        await resultsController.loadResults(
          target: target,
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
        'Tidak bisa membuka aplikasi peta di perangkat ini.',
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

    return Scaffold(
      appBar: AppBar(title: Text(widget.target?.label ?? 'Hasil pencarian')),
      body: SafeArea(
        child: widget.target == null
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Pilih obat terlebih dahulu.',
                  style: textTheme.bodyLarge?.copyWith(color: colors.teks2),
                ),
              )
            : ListenableBuilder(
                listenable: Listenable.merge(<Listenable>[
                  resultsController,
                  locationController,
                ]),
                builder: (BuildContext context, _) {
                  if (locationController.coordinate == null) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Pilih lokasi atau area agar jarak apotek bisa dihitung.',
                            style: textTheme.bodyLarge?.copyWith(
                              color: colors.teks2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () => _pickAreaFallback(
                              locationController,
                              resultsController,
                            ),
                            child: const Text('Pilih area'),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: Wrap(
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
                              label: 'Dalam ${resultsController.radiusKm} km',
                              selected: false,
                              trailingIcon: Icons.keyboard_arrow_down,
                              onTap: () => _openRadiusSheet(resultsController),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: _buildBody(
                          resultsController.state,
                          resultsController.radiusKm,
                          colors,
                          textTheme,
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildBody(
    ResultsState state,
    int radiusKm,
    AppColors colors,
    TextTheme textTheme,
  ) {
    switch (state) {
      case ResultsLoading():
        return Center(
          child: CircularProgressIndicator(color: colors.hijau),
        );
      case ResultsEmpty():
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Belum ada apotek berstok dalam radius $radiusKm km. Coba perluas jarak atau matikan filter Buka sekarang.',
            style: textTheme.bodyLarge?.copyWith(color: colors.teks2),
          ),
        );
      case ResultsData(:final List<SearchResult> results, :final DateTime searchedAt):
        final SearchResult top = results.first;
        final List<SearchResult> others = results.skip(1).toList();
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: <Widget>[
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
}
