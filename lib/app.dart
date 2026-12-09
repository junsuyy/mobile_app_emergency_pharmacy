import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'controllers/location_controller.dart';
import 'controllers/medicine_search_controller.dart';
import 'core/app_theme.dart';
import 'data/json_asset_data_source.dart';
import 'data/pharmacy_repository.dart';
import 'services/app_clock.dart';
import 'services/location_provider.dart';
import 'services/medicine_search_service.dart';
import 'services/text_matcher.dart';
import 'ui/screens/home_screen.dart';

/// Inheritance: InheritedWidget providing shared controllers to screens.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.medicineSearchController,
    required this.locationController,
    required super.child,
  });

  final MedicineSearchController medicineSearchController;
  final LocationController locationController;

  static AppScope of(BuildContext context) {
    final AppScope? scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing from the widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return medicineSearchController != oldWidget.medicineSearchController ||
        locationController != oldWidget.locationController;
  }
}

/// Polymorphism: configures MaterialApp to follow system light/dark themes and provide AppScope.
class ApotekDaruratApp extends StatefulWidget {
  const ApotekDaruratApp({
    super.key,
    this.searchController,
    this.locationController,
  });

  final MedicineSearchController? searchController;
  final LocationController? locationController;

  @override
  State<ApotekDaruratApp> createState() => _ApotekDaruratAppState();
}

class _ApotekDaruratAppState extends State<ApotekDaruratApp> {
  MedicineSearchController? _ownedSearchController;
  LocationController? _ownedLocationController;

  MedicineSearchController get _searchController {
    return widget.searchController ?? _ownedSearchController!;
  }

  LocationController get _locationController {
    return widget.locationController ?? _ownedLocationController!;
  }

  @override
  void initState() {
    super.initState();
    if (widget.searchController == null) {
      final SystemClock clock = SystemClock();
      final PharmacyRepository repository = PharmacyRepository(
        dataSource: JsonAssetDataSource(now: clock.now),
      );
      _ownedSearchController = MedicineSearchController(
        repository: repository,
        searchService: MedicineSearchService(
          repository: repository,
          matcher: const FuzzyMatcher(),
        ),
      )..initialize();
    }
    if (widget.locationController == null) {
      _ownedLocationController = LocationController(
        locationProvider: const GpsLocationProvider(),
      );
    }
  }

  @override
  void dispose() {
    _ownedSearchController?.dispose();
    _ownedLocationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      medicineSearchController: _searchController,
      locationController: _locationController,
      child: MaterialApp(
        title: 'ApotekDarurat',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        builder: (BuildContext context, Widget? child) {
          final SystemUiOverlayStyle? overlayStyle =
              Theme.of(context).appBarTheme.systemOverlayStyle;
          if (overlayStyle == null || child == null) {
            return child ?? const SizedBox.shrink();
          }
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlayStyle,
            child: child,
          );
        },
        home: const HomeScreen(),
      ),
    );
  }
}
