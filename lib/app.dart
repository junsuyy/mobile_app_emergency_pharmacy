import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'controllers/location_controller.dart';
import 'controllers/medicine_search_controller.dart';
import 'controllers/results_controller.dart';
import 'core/app_theme.dart';
import 'data/json_asset_data_source.dart';
import 'data/pharmacy_repository.dart';
import 'services/action_launcher.dart';
import 'services/app_clock.dart';
import 'services/location_provider.dart';
import 'services/medicine_search_service.dart';
import 'services/pharmacy_search_service.dart';
import 'services/route_provider.dart';
import 'services/substitute_service.dart';
import 'services/text_matcher.dart';
import 'ui/screens/main_shell_screen.dart';

/// Inheritance: InheritedWidget providing shared controllers to screens.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.medicineSearchController,
    required this.locationController,
    required this.resultsController,
    required this.actionLauncher,
    required this.routeProvider,
    required this.clock,
    required this.themeMode,
    required this.onToggleTheme,
    required super.child,
  });

  final MedicineSearchController medicineSearchController;
  final LocationController locationController;
  final ResultsController resultsController;
  final ActionLauncher actionLauncher;
  final RouteProvider routeProvider;
  final AppClock clock;
  final ThemeMode themeMode;
  final void Function(Brightness currentBrightness) onToggleTheme;

  static AppScope of(BuildContext context) {
    final AppScope? scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing from the widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return medicineSearchController != oldWidget.medicineSearchController ||
        locationController != oldWidget.locationController ||
        resultsController != oldWidget.resultsController ||
        actionLauncher != oldWidget.actionLauncher ||
        routeProvider != oldWidget.routeProvider ||
        clock != oldWidget.clock ||
        themeMode != oldWidget.themeMode;
  }
}

/// Polymorphism: configures MaterialApp to follow system light/dark themes and provide AppScope.
class ApotekDaruratApp extends StatefulWidget {
  const ApotekDaruratApp({
    super.key,
    this.searchController,
    this.locationController,
    this.resultsController,
    this.actionLauncher,
    this.routeProvider,
    this.clock,
  });

  final MedicineSearchController? searchController;
  final LocationController? locationController;
  final ResultsController? resultsController;
  final ActionLauncher? actionLauncher;
  final RouteProvider? routeProvider;
  final AppClock? clock;

  @override
  State<ApotekDaruratApp> createState() => _ApotekDaruratAppState();
}

class _ApotekDaruratAppState extends State<ApotekDaruratApp> {
  MedicineSearchController? _ownedSearchController;
  LocationController? _ownedLocationController;
  ResultsController? _ownedResultsController;
  late final AppClock _clock;
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme(Brightness currentBrightness) {
    setState(() {
      _themeMode = currentBrightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  MedicineSearchController get _searchController {
    return widget.searchController ?? _ownedSearchController!;
  }

  LocationController get _locationController {
    return widget.locationController ?? _ownedLocationController!;
  }

  ResultsController get _resultsController {
    return widget.resultsController ?? _ownedResultsController!;
  }

  ActionLauncher get _actionLauncher {
    return widget.actionLauncher ?? const UrlActionLauncher();
  }

  RouteProvider get _routeProvider {
    return widget.routeProvider ?? const StraightLineRouteProvider();
  }

  @override
  void initState() {
    super.initState();
    _clock = widget.clock ?? SimulatedClock();
    final PharmacyRepository? sharedRepository =
        (widget.searchController == null || widget.resultsController == null)
            ? PharmacyRepository(
                dataSource: JsonAssetDataSource(now: _clock.now),
              )
            : null;

    if (widget.searchController == null) {
      _ownedSearchController = MedicineSearchController(
        repository: sharedRepository!,
        searchService: MedicineSearchService(
          repository: sharedRepository,
          matcher: const FuzzyMatcher(),
        ),
      )..initialize();
    }
    if (widget.locationController == null) {
      _ownedLocationController = LocationController(
        locationProvider: const GpsLocationProvider(),
      );
    }
    if (widget.resultsController == null) {
      _ownedResultsController = ResultsController(
        repository: sharedRepository!,
        searchService: PharmacySearchService(
          repository: sharedRepository,
          clock: _clock,
        ),
        substituteService: SubstituteService(repository: sharedRepository),
      );
    }
  }

  @override
  void dispose() {
    _ownedSearchController?.dispose();
    _ownedLocationController?.dispose();
    _ownedResultsController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      medicineSearchController: _searchController,
      locationController: _locationController,
      resultsController: _resultsController,
      actionLauncher: _actionLauncher,
      routeProvider: _routeProvider,
      clock: _clock,
      themeMode: _themeMode,
      onToggleTheme: _toggleTheme,
      child: MaterialApp(
        title: 'ApotekDarurat',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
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
        home: const MainShellScreen(),
      ),
    );
  }
}
