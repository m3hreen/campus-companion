import 'package:flutter/material.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import 'package:geocoding/geocoding.dart';
import '../l10n/app_localizations.dart';

// Displays live weather information based on the user's current location.
class WeatherCard extends StatefulWidget {
  // Create the weather card.
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  // Services used to retrieve the user's location, weather and place information.
  final LocationService _locationService = LocationService();
  final WeatherService _weatherService = WeatherService();
  final Geocoding _geocoding = Geocoding();

  // Store the retrieved weather data and the current loading or error state.
  Map<String, dynamic>? _weather;
  bool _isLoading = false;
  String? _error;

  // Display a default location label until the user's location is retrieved.
  String _locationName = 'Current location';

  // Retrieve the user's location and use its coordinates to request weather data.
  Future<void> _loadWeather() async {
    // Reset previous results and show the loading state.
    setState(() {
      _isLoading = true;
      _error = null;
      _weather = null;
    });

    try {
      // Retrieve the device's current location.
      final position =
      await _locationService.getCurrentLocation();

      // Use the coordinates as a fallback if the location name cannot be found.
      String locationName =
          '${position.latitude.toStringAsFixed(3)}, '
          '${position.longitude.toStringAsFixed(3)}';

      try {
        // Convert the coordinates into a readable place name.
        final placemarks = await _geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        // Use the first matching placemark when location details are available.
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          // Collect the city and province while ignoring missing values.
          final parts = [
            place.locality,
            place.administrativeArea,
          ].whereType<String>()
              .where((part) => part.isNotEmpty)
              .toList();

          // Combine the available place details into one location label.
          if (parts.isNotEmpty) {
            locationName = parts.join(', ');
          }
        }
      } catch (_) {
        // If reverse geocoding fails, display coordinates instead.
      }

      // Retrieve weather using the current coordinates.
      final weather = await _weatherService.getWeather(
        position.latitude,
        position.longitude,
      );

      // Stop if the widget has been removed before the request finishes.
      if (!mounted) return;

      // Store the retrieved weather and readable location name.
      setState(() {
        _weather = weather;
        _locationName = locationName;
      });
    } catch (e) {
      // Avoid updating the UI if the widget is no longer active.
      if (!mounted) return;

      // Store the error message so it can be displayed to the user.
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      // Reset the loading state after the request succeeds or fails.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

<<<<<<< HEAD
  String _localizedWeatherDescription(
      int code,
      AppLocalizations l10n,
      ) {
    if (code == 0) return l10n.clearSky;
    if (code == 1) return l10n.mainlyClear;
    if (code == 2) return l10n.partlyCloudy;
    if (code == 3) return l10n.overcast;
    if (code == 45 || code == 48) return l10n.foggy;
    if (code >= 51 && code <= 57) return l10n.drizzle;
    if (code >= 61 && code <= 67) return l10n.rainy;
    if (code >= 71 && code <= 77) return l10n.snowy;
    if (code >= 80 && code <= 82) return l10n.rainShowers;
    if (code == 85 || code == 86) return l10n.snowShowers;
    if (code >= 95 && code <= 99) return l10n.thunderstorm;

    return l10n.unknownWeather;
  }

  String _localizedError(
      String error,
      AppLocalizations l10n,
      ) {
    switch (error) {
      case 'Please enable location services.':
        return l10n.enableLocationServices;
      case 'Location permission was denied.':
        return l10n.locationDenied;
      case 'Please allow location access in your app settings.':
        return l10n.allowLocationAccess;
      case 'Failed to retrieve weather.':
        return l10n.weatherFailed;
      default:
        return l10n.weatherUnavailable;
    }
  }

=======
  // Select an icon based on the weather code returned by Open-Meteo.
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
  IconData _getWeatherIcon(int code) {
    // Display a sun icon for clear or mainly clear conditions.
    if (code == 0 || code == 1) return Icons.wb_sunny;

    // Use a cloud icon for cloudy and overcast conditions.
    if (code == 2 || code == 3) return Icons.cloud;

    // Represent snowfall with a snowflake icon.
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code == 85 || code == 86) return Icons.ac_unit;

    // Display a thunderstorm icon for storm-related conditions.
    if (code >= 95) return Icons.thunderstorm;

    // Use a water drop icon for rain and drizzle conditions.
    if (code >= 51 && code <= 82) return Icons.water_drop;

    // Use a general cloud icon for any remaining weather codes.
    return Icons.cloud_outlined;
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve the current theme colours for the card and its contents.
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    // Build the weather card with content that changes based on the request state.
    return Card(
      elevation: 0,
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Show a loading indicator while location and weather data are retrieved.
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )

            // Display the weather details when a successful response is available.
            else if (_weather != null) ...[
              Row(
                children: [
                  // Display an icon representing the current weather conditions.
                  Icon(
                    _getWeatherIcon(
                      _weather!['weather_code'],
                    ),
                    size: 48,
                    color: colors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 18),

                  // Show the temperature, weather description and location.
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_weather!['temperature_2m']}°C',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // Convert the weather code into a readable description.
                        Text(
                          _localizedWeatherDescription(
                            _weather!['weather_code'],
                            l10n,
                          ),
                        ),
<<<<<<< HEAD
                        Text(
                          _locationName == 'Current location'
                              ? l10n.currentLocation
                              : _locationName,
                        ),
=======

                        // Display the city or coordinates associated with the weather.
                        Text(_locationName),
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Divider(),

              // Display additional weather information.
              Text(
                '${l10n.feelsLike}: '
                    '${_weather!['apparent_temperature']}°C',
              ),
              const SizedBox(height: 5),
              Text(
                '${l10n.windSpeed}: '
                    '${_weather!['wind_speed_10m']} km/h',
              ),
              const SizedBox(height: 12),
<<<<<<< HEAD
              Text(
                l10n.weatherData,
                style: const TextStyle(fontSize: 11),
              ),
            ] else ...[
              Row(
=======

              // Identify the external source providing the weather data.
              const Text(
                'Weather data: Open-Meteo',
                style: TextStyle(fontSize: 11),
              ),
            ]

            // Display an introductory message before weather data is loaded.
            else ...[
              const Row(
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
                children: [
                  const Icon(Icons.cloud_outlined, size: 45),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(l10n.weatherDescription),
                  ),
                ],
              ),
            ],

            // Display an error message if retrieving the location or weather fails.
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _localizedError(_error!, l10n),
                style: TextStyle(color: colors.error),
              ),
            ],

            const SizedBox(height: 15),

<<<<<<< HEAD
            Text(
              l10n.weatherPrivacy,
              style: const TextStyle(fontSize: 11),
=======
            // Inform the user that their location is used to retrieve local weather.
            const Text(
              'Your location is sent to Open-Meteo '
                  'to retrieve local weather.',
              style: TextStyle(fontSize: 11),
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
            ),

            const SizedBox(height: 10),

            // Provide a button to retrieve or refresh the weather information.
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                // Disable the button while a request is already in progress.
                onPressed: _isLoading ? null : _loadWeather,
                icon: const Icon(Icons.my_location),
                // Change the button label depending on whether weather data exists.
                label: Text(
                  _weather == null
                      ? l10n.useMyLocation
                      : l10n.refreshWeather,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}