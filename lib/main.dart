import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'controllers/medicine_search_controller.dart';
import 'data/json_asset_data_source.dart';
import 'data/pharmacy_repository.dart';
import 'services/app_clock.dart';
import 'services/medicine_search_service.dart';
import 'services/text_matcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final SystemClock clock = SystemClock();
  final PharmacyRepository repository = PharmacyRepository(
    dataSource: JsonAssetDataSource(now: clock.now),
  );
  final MedicineSearchService searchService = MedicineSearchService(
    repository: repository,
    matcher: const FuzzyMatcher(),
  );
  final MedicineSearchController searchController = MedicineSearchController(
    repository: repository,
    searchService: searchService,
  )..initialize();

  runApp(ApotekDaruratApp(searchController: searchController));
}
