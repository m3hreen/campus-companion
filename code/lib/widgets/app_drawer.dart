// Drawer navigation shares the same selected index as the bottom bar.
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

// Displays the app navigation drawer and provides access to dark mode.
class AppDrawer extends StatelessWidget {
  // Creates the drawer with the current page and dark mode settings.
  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onPageSelected,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  // Index of the currently selected page.
  final int selectedIndex;

  // Callback used to notify the parent when another page is selected.
  final ValueChanged<int> onPageSelected;

  // Indicates whether dark mode is currently enabled.
  final bool darkMode;

  // Callback used when the user changes the dark mode setting.
  final ValueChanged<bool> onDarkModeChanged;

<<<<<<< HEAD
=======
  // Page titles displayed in the drawer, in navigation order.
  static const List<String> _titles = [
    'Home', 'Academics', 'Study', 'Insights', 'Campus Map', 'Settings',
  ];

  // Icons corresponding to each page title.
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
  static const List<IconData> _icons = [
    Icons.home_outlined, Icons.menu_book_outlined, Icons.timer_outlined,
    Icons.bar_chart, Icons.map_outlined, Icons.settings_outlined,
  ];

  // Builds the drawer with navigation options and the dark mode switch.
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
          // Removes the default ListView padding.
          padding: EdgeInsets.zero,
          children: [
            // Displays the app name, icon, and introductory text.
            DrawerHeader(
              // Uses the theme's primary container color for the header.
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
<<<<<<< HEAD
            for (int index = 0; index < titles.length; index++)
=======

            // Generates one navigation item for each page.
            for (int index = 0; index < _titles.length; index++)
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
              ListTile(
                // Displays the icon and title associated with the current index.
                leading: Icon(_icons[index]),
<<<<<<< HEAD
                title: Text(titles[index]),
=======
                title: Text(_titles[index]),

                // Highlights the navigation item for the currently selected page.
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
                selected: selectedIndex == index,

                // Handles navigation when the user taps a page.
                onTap: () {
                  // Close the drawer before changing the selected page.
                  Navigator.pop(context);
                  onPageSelected(index);
                },
              ),

            // Separates the navigation items from the dark mode setting.
            const Divider(),

            // Allows the user to turn dark mode on or off.
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
<<<<<<< HEAD
              title: Text(l10n.darkMode),
=======
              title: const Text('Dark mode'),

              // Shows the current dark mode setting.
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
              value: darkMode,

              // Notifies the parent when the switch is changed.
              onChanged: onDarkModeChanged,
            ),
          ],
        ),
      ),
    );
  }
}