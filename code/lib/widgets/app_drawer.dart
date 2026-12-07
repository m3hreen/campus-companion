// Drawer navigation shares the same selected index as the bottom bar.
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onPageSelected,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onPageSelected;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  static const List<IconData> _icons = [
    Icons.home_outlined, Icons.menu_book_outlined, Icons.timer_outlined,
    Icons.bar_chart, Icons.map_outlined, Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final titles = [
      l10n.home,
      l10n.academics,
      l10n.study,
      l10n.insights,
      l10n.campusMap,
      l10n.settings,
    ];
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.school_outlined, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    l10n.appTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(l10n.planCampusDay),
                ],
              ),
            ),
            for (int index = 0; index < titles.length; index++)
              ListTile(
                leading: Icon(_icons[index]),
                title: Text(titles[index]),
                selected: selectedIndex == index,
                onTap: () {
                  // Close the drawer before changing the selected page.
                  Navigator.pop(context);
                  onPageSelected(index);
                },
              ),
            const Divider(),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: Text(l10n.darkMode),
              value: darkMode,
              onChanged: onDarkModeChanged,
            ),
          ],
        ),
      ),
    );
  }
}
