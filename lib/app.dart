import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'ui/screens/home_screen.dart';

/// Inheritance: InheritedWidget shell that will expose shared controllers and services to screens.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required super.child});

  static AppScope of(BuildContext context) {
    final AppScope? scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing from the widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}

/// Polymorphism: configures MaterialApp to switch between light and dark themes from system settings.
class ApotekDaruratApp extends StatelessWidget {
  const ApotekDaruratApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScope(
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
