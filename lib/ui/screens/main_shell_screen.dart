import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import 'emergency_screen.dart';
import 'home_screen.dart';
import 'pharmacies_screen.dart';

/// Inheritance: top-level three-tab NavigationBar shell separating Cari, Apotek, and Darurat.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _tabs = <Widget>[
    HomeScreen(onOpenPharmaciesTab: () => _onDestinationSelected(1)),
    const PharmaciesScreen(),
    const EmergencyScreen(),
  ];

  void _onDestinationSelected(int index) {
    if (index == _selectedIndex) {
      return;
    }
    if (index != 0) {
      FocusScope.of(context).unfocus();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: List<Widget>.generate(_tabs.length, (int index) {
          return TickerMode(
            enabled: index == _selectedIndex,
            child: _tabs[index],
          );
        }, growable: false),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.garis)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: colors.permukaan,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            indicatorColor: colors.permukaan2,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((
              Set<WidgetState> states,
            ) {
              final bool selected = states.contains(WidgetState.selected);
              return textTheme.bodyMedium!.copyWith(
                color: selected ? colors.teks : colors.teks2,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              );
            }),
          ),
          child: NavigationBar(
            height: 64,
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onDestinationSelected,
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.search_outlined, color: colors.teks2),
                selectedIcon: Icon(Icons.search, color: colors.hijau),
                label: 'Cari',
              ),
              NavigationDestination(
                icon: Icon(Icons.local_pharmacy_outlined, color: colors.teks2),
                selectedIcon: Icon(Icons.local_pharmacy, color: colors.hijau),
                label: 'Apotek',
              ),
              NavigationDestination(
                icon: Icon(Icons.emergency_outlined, color: colors.teks2),
                selectedIcon: Icon(Icons.emergency, color: colors.darurat),
                label: 'Darurat',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
