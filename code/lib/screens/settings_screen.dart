import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

// Displays settings. MainScreen and the app root own the saved values.
class SettingsScreen extends StatelessWidget {
  // Creates the settings screen with the current preferences and change callbacks.
  const SettingsScreen({
    super.key,
    required this.darkMode,
    required this.onDarkModeChanged,
    required this.locale,
    required this.onLocaleChanged,
    this.remindersEnabled = false,
    this.onRemindersChanged,
    this.updatingReminders = false,
  });

  // Appearance settings are managed by the app root.
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  // language preference
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  // MainScreen will handle permission, storage and reminder scheduling.
  final bool remindersEnabled;
  final ValueChanged<bool>? onRemindersChanged;
  final bool updatingReminders;

  // Builds the settings screen with appearance, language, notification and storage options.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // --------------------------------------------------
        // APPEARANCE
        // --------------------------------------------------

        Text(l10n.appearance, style: textTheme.titleLarge),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(l10n.darkMode),
            subtitle: const Text('Change the appearance of every screen.'),
            value: darkMode,
            onChanged: onDarkModeChanged,
          ),
        ),
        const SizedBox(height: 24),

        // --------------------------------------------------
        // LANGUAGE PREFERENCE
        // --------------------------------------------------
        const SizedBox(height: 24),

        Text(l10n.language, style: textTheme.titleLarge),
        const SizedBox(height: 12),

        Card(
          child: ListTile(
            leading: const Icon(Icons.language),
            title: const Text('App Language'),
            subtitle: const Text(
              'Choose your preferred language.',
            ),
            trailing: DropdownButton<Locale>(
              value: locale,
              underline: const SizedBox.shrink(),
              items: [
                DropdownMenuItem(
                  value: Locale('en'),
                  child: Text('English'),
                ),
                DropdownMenuItem(
                  value: Locale('fr'),
                  child: Text('Français'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  onLocaleChanged(value);
                }
              },
            ),
          ),
        ),
        // --------------------------------------------------
        // ASSIGNMENT NOTIFICATIONS
        // --------------------------------------------------
        Text(l10n.notifications, style: textTheme.titleLarge),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(l10n.assignmentReminders),
            subtitle: Text(
              updatingReminders
                  ? 'Updating reminders…'
                  : 'Receive Android notifications at assignment deadlines. '
                        'Android may delay delivery.',
            ),
            value: remindersEnabled,

            // Disable while a permission or scheduling operation is running.
            onChanged: updatingReminders ? null : onRemindersChanged,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Enabling reminders asks for notification permission. '
          'Completed assignments do not receive deadline reminders.',
        ),
        const SizedBox(height: 24),

        // --------------------------------------------------
        // LOCAL STORAGE
        // --------------------------------------------------
        Text(l10n.savedOnDevice, style: textTheme.titleLarge),
        const SizedBox(height: 12),
        const Text(
          'Your courses, assignments, saved study sessions, daily goal '
          'and dark mode preference remain available after restarting '
          'the app.',
        ),
      ],
    );
  }
}