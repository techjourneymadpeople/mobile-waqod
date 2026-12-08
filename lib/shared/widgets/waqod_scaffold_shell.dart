import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:waqod/app/theme/app_spacing.dart';

/// Primary bottom navigation destinations defined by Waqod Information Architecture.
enum WaqodDestination {
  home(
    label: 'Beranda',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  quran(
    label: "Qur'an",
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
  ),
  prayer(
    label: 'Salat',
    icon: Icons.schedule_outlined,
    selectedIcon: Icons.schedule_rounded,
  ),
  hadith(
    label: 'Hadis',
    icon: Icons.format_quote_outlined,
    selectedIcon: Icons.format_quote_rounded,
  ),
  calendar(
    label: 'Kalender',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month_rounded,
  );

  const WaqodDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Responsive application shell supporting mobile [NavigationBar] and
/// tablet [NavigationRail] for widths >= 600 dp.
class WaqodScaffoldShell extends StatelessWidget {
  const WaqodScaffoldShell({
    super.key,
    required this.navigationShell,
    required this.onOpenSettings,
  });

  static const double tabletBreakpoint = 600;

  final StatefulNavigationShell navigationShell;
  final VoidCallback onOpenSettings;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentDestination =
        WaqodDestination.values[navigationShell.currentIndex];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= tabletBreakpoint;

        return Scaffold(
          appBar: AppBar(
            title: Text(currentDestination.label),
            actions: [
              IconButton(
                onPressed: onOpenSettings,
                tooltip: 'Pengaturan',
                icon: const Icon(Icons.settings_outlined),
              ),
              const SizedBox(width: AppSpacing.s4),
            ],
          ),
          body: isTablet
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: navigationShell.currentIndex,
                      onDestinationSelected: _onDestinationSelected,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final destination in WaqodDestination.values)
                          NavigationRailDestination(
                            icon: Icon(destination.icon),
                            selectedIcon: Icon(destination.selectedIcon),
                            label: Text(destination.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: navigationShell),
                  ],
                )
              : navigationShell,
          bottomNavigationBar: isTablet
              ? null
              : NavigationBar(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onDestinationSelected,
                  destinations: [
                    for (final destination in WaqodDestination.values)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.selectedIcon),
                        label: destination.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}
