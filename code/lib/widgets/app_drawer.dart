// Drawer navigation shares the same selected index as the bottom bar.
import 'package:flutter/material.dart';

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

  // Page titles displayed in the drawer, in navigation order.
  static const List<String> _titles = [
    'Home', 'Academics', 'Study', 'Insights', 'Campus Map', 'Settings',
  ];

  // Icons corresponding to each page title.
  static const List<IconData> _icons = [
    Icons.home_outlined, Icons.menu_book_outlined, Icons.timer_outlined,
    Icons.bar_chart, Icons.map_outlined, Icons.settings_outlined,
  ];

  // Builds the drawer with navigation options and the dark mode switch.
  @override
  Widget build(BuildContext context) {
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
                  Text('Campus Companion', style: Theme.of(context).textTheme.titleLarge),
                  const Text('Plan your campus day'),
                ],
              ),
            ),

            // Generates one navigation item for each page.
            for (int index = 0; index < _titles.length; index++)
              ListTile(
                // Displays the icon and title associated with the current index.
                leading: Icon(_icons[index]),
                title: Text(_titles[index]),

                // Highlights the navigation item for the currently selected page.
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
              title: const Text('Dark mode'),

              // Shows the current dark mode setting.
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