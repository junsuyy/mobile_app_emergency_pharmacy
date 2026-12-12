import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'controllers/location_controller.dart';
import 'controllers/medicine_search_controller.dart';
import 'controllers/results_controller.dart';
import 'data/json_asset_data_source.dart';
import 'data/pharmacy_repository.dart';
import 'services/app_clock.dart';
import 'services/location_provider.dart';
import 'services/medicine_search_service.dart';
import 'services/pharmacy_search_service.dart';
import 'services/route_provider.dart';
import 'services/substitute_service.dart';
import 'services/text_matcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final SimulatedClock clock = SimulatedClock();
  final PharmacyRepository repository = PharmacyRepository(
    dataSource: JsonAssetDataSource(now: clock.now),
  );
  final MedicineSearchController searchController = MedicineSearchController(
    repository: repository,
    searchService: MedicineSearchService(
      repository: repository,
      matcher: const FuzzyMatcher(),
    ),
  )..initialize();
  final LocationController locationController = LocationController(
    locationProvider: const GpsLocationProvider(),
    labelResolver: const AreaLabelResolver(),
  );
  final ResultsController resultsController = ResultsController(
    repository: repository,
    searchService: PharmacySearchService(repository: repository, clock: clock),
    substituteService: SubstituteService(repository: repository),
  );

  runApp(
    ApotekDaruratApp(
      searchController: searchController,
      locationController: locationController,
      resultsController: resultsController,
      routeProvider: const OsrmRouteProvider(),
      clock: clock,
    ),
  );
}
