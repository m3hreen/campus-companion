import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/main_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/notification_service.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';

// Sets up the theme and chooses the first screen.
class CampusCompanionApp extends StatefulWidget {
  const CampusCompanionApp({super.key});

  @override
  State<CampusCompanionApp> createState() => _CampusCompanionAppState();
}

// Manages app-wide preferences, including the theme, language and startup screen.
class _CampusCompanionAppState extends State<CampusCompanionApp> {
  // --------------------------------------------------
  // APP STATE
  // --------------------------------------------------

  // Keys used to store and retrieve saved preferences.
  static const String _languageKey = 'campus_language';
  static const String _darkModeKey = 'campus_dark_mode';

  // The currently selected language and appearance settings.
  Locale _locale = const Locale('en');
  bool _darkMode = false;

  // Tracks whether the user has entered the app and whether preferences are loading.
  bool _hasBegun = false;
  bool _loadingTheme = true;

  // Tracks preference loading and saving errors so the app can offer a retry.
  bool _themeLoadFailed = false;
  bool _themeSaveFailed = false;

  // Updates the selected language and saves the preference for future launches.
  Future<void> _setLocale(Locale locale) async {
    setState(() {
      _locale = locale;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _languageKey,
        locale.languageCode,
      );
    } catch (e) {
      debugPrint('Could not save language preference: $e');
    }
  }

  // Keep rapid theme changes in the order they were made.
  // Queues preference saves so an older selection cannot overwrite a newer one.
  Future<void> _pendingThemeSave = Future<void>.value();

  @override
  void initState() {
    super.initState();

    // Restore saved preferences when the app first starts.
    _loadTheme();
  }

  // --------------------------------------------------
  // RESTORE THEME AND CHECK HOW THE APP WAS OPENED
  // --------------------------------------------------

  // Loads the saved theme and language, then checks whether a notification opened the app.
  Future<void> _loadTheme() async {
    // Show the loading screen while preferences are being retrieved.
    setState(() {
      _loadingTheme = true;
      _themeLoadFailed = false;
    });

    // Hold the saved values until both preferences have been retrieved.
    late final bool savedDarkMode;
    late final String savedLanguage;

    try {
      final SharedPreferences prefs =
        await SharedPreferences.getInstance();

      // Use default settings if the user has not saved preferences yet.
      savedDarkMode = prefs.getBool(_darkModeKey) ?? false;
      savedLanguage = prefs.getString(_languageKey) ?? 'en';
    } catch (_) {
      // Avoid updating the widget if it has been removed from the widget tree.
      if (!mounted) return;

      setState(() {
        _themeLoadFailed = true;
        _loadingTheme = true;
      });

      return;
    }

    if (!mounted) return;

    // Check whether the app was launched by tapping an assignment notification.
    int? launchAssignmentId;

    try {
      launchAssignmentId = await NotificationService.instance
          .getLaunchAssignmentId();
    } catch (_) {
      debugPrint('Could not check the notification launch.');
    }

    if (!mounted) return;

    // Apply the restored preferences and choose whether to skip the welcome screen.
    setState(() {
      _darkMode = savedDarkMode;
      _locale = Locale(savedLanguage);

      if (launchAssignmentId != null) {
        _hasBegun = true;
      }

      _loadingTheme = false;
    });
  }


  // --------------------------------------------------
  // APPLY AND SAVE DARK MODE
  // --------------------------------------------------

  // Updates the app's appearance immediately and starts saving the new preference.
  void _setDarkMode(bool value) {
    setState(() {
      _darkMode = value;
    });

    _saveTheme();
  }

  // Saves the current dark mode setting and tracks whether the save succeeds.
  void _saveTheme() {
    // Capture this choice before another switch change occurs.
    final bool value = _darkMode;

    // Add this save to the queue so preference updates happen in order.
    _pendingThemeSave = _pendingThemeSave.then((_) async {
      try {
        final SharedPreferences prefs = await SharedPreferences.getInstance();

        final bool saved = await prefs.setBool(_darkModeKey, value);

        // Treat an unsuccessful save as an error so the retry message can appear.
        if (!saved) {
          throw StateError('Theme could not be saved');
        }

        if (!mounted) return;

        // Clear the error message after a successful save.
        setState(() {
          _themeSaveFailed = false;
        });
      } catch (_) {
        if (!mounted) return;

        // Keep track of the failure so the user can retry saving the preference.
        setState(() {
          _themeSaveFailed = true;
        });
      }
    });
  }

  // --------------------------------------------------
  // WELCOME SCREEN
  // --------------------------------------------------

  // Marks the welcome screen as completed and allows the user to enter the app.
  void _begin() {
    setState(() {
      _hasBegun = true;
    });
  }

  // --------------------------------------------------
  // SHARED THEME
  // --------------------------------------------------

  // Builds the shared light or dark theme used across the application.
  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,

      // Generate a consistent colour scheme based on the app's teal colour.
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF397D78),
        brightness: brightness,
      ),

      // Use a different background colour depending on the selected appearance.
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF7F8F7)
          : const Color(0xFF121817),

      // Keep app bars visually consistent across screens.
      appBarTheme: const AppBarTheme(elevation: 0, centerTitle: false),

      // Use consistent shapes and spacing throughout the app.
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),

      // Apply the same padding and rounded corners to filled buttons.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // Define the default appearance of cards throughout the app.
      cardTheme: CardThemeData(
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  // --------------------------------------------------
  // BUILD THE APP
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Companion',

      // Provide both themes and switch between them using the saved preference.
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,

      // Apply the currently selected language to the application.
      locale: _locale,

      // List the languages supported by the app.
      supportedLocales: const [
        Locale('en'),
        Locale('fr'),
      ],

      // Register localization delegates for app text and Flutter widgets.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Keep failed theme saves visible until a retry succeeds.
      builder: (context, child) {
        return Column(
          children: [
            // Display a warning with a retry option if saving the theme fails.
            if (_themeSaveFailed)
              Material(
                color: Theme.of(context).colorScheme.errorContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('Your theme could not be saved.'),
                        ),
                        TextButton(
                          onPressed: _saveTheme,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Allow the selected screen to occupy the remaining available space.
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },

      // Restore preferences and check notification launch details first.
      home: _loadingTheme
          ? Scaffold(
              body: Center(
                // Show a retry option if preferences could not be loaded.
                child: _themeLoadFailed
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Could not load your theme preference.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: _loadTheme,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    // Show a loading indicator while preferences are being restored.
                    : const CircularProgressIndicator(),
              ),
            )
          // Open the main screen if the user has already begun or entered through a notification.
          : _hasBegun
          ? MainScreen(darkMode: _darkMode, onDarkModeChanged: _setDarkMode, locale: _locale, onLocaleChanged: _setLocale,)
          // Otherwise, show the welcome screen before entering the app.
          : WelcomeScreen(onBegin: _begin),
    );
  }
}
