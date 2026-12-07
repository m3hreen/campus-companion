
import 'package:flutter/material.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import 'package:geocoding/geocoding.dart';
import '../l10n/app_localizations.dart';

// Displays live weather information based on the user's current location.
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  // Services used to retrieve location, weather and place information.
  final LocationService _locationService = LocationService();
  final WeatherService _weatherService = WeatherService();
  final Geocoding _geocoding = Geocoding();

  // Store retrieved weather data and loading or error state.
  Map<String, dynamic>? _weather;
  bool _isLoading = false;
  String? _error;

  String _locationName = 'Current location';

  // Retrieve the user's location and request weather data.
  Future<void> _loadWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _weather = null;
    });

    try {
      final position = await _locationService.getCurrentLocation();

      // Use coordinates as a fallback if reverse geocoding fails.
      String locationName =
          '${position.latitude.toStringAsFixed(3)}, '
          '${position.longitude.toStringAsFixed(3)}';

      try {
        final placemarks =
            await _geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          final parts = [
            place.locality,
            place.administrativeArea,
          ]
              .whereType<String>()
              .where((part) => part.isNotEmpty)
              .toList();

          if (parts.isNotEmpty) {
            locationName = parts.join(', ');
          }
        }
      } catch (_) {
        // Display coordinates if reverse geocoding fails.
      }

      final weather = await _weatherService.getWeather(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        _weather = weather;
        _locationName = locationName;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Converts weather codes into localized descriptions.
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

  // Converts errors into localized messages.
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

  // Selects an icon based on the Open-Meteo weather code.
  IconData _getWeatherIcon(int code) {
    if (code == 0 || code == 1) return Icons.wb_sunny;
    if (code == 2 || code == 3) return Icons.cloud;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code == 85 || code == 86) return Icons.ac_unit;
    if (code >= 95) return Icons.thunderstorm;
    if (code >= 51 && code <= 82) return Icons.water_drop;

    return Icons.cloud_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Card(
      elevation: 0,
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )

            // Display weather details after a successful response.
            else if (_weather != null) ...[
              Row(
                children: [
                  Icon(
                    _getWeatherIcon(_weather!['weather_code']),
                    size: 48,
                    color: colors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_weather!['temperature_2m']}°C',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _localizedWeatherDescription(
                            _weather!['weather_code'],
                            l10n,
                          ),
                        ),
                        Text(
                          _locationName == 'Current location'
                              ? l10n.currentLocation
                              : _locationName,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Divider(),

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

              Text(
                l10n.weatherData,
                style: const TextStyle(fontSize: 11),
              ),
            ]

            // Display an introductory message before weather is loaded.
            else ...[
              Row(
                children: [
                  const Icon(Icons.cloud_outlined, size: 45),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(l10n.weatherDescription),
                  ),
                ],
              ),
            ],

            // Display an error if location or weather retrieval fails.
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _localizedError(_error!, l10n),
                style: TextStyle(color: colors.error),
              ),
            ],

            const SizedBox(height: 15),

            Text(
              l10n.weatherPrivacy,
              style: const TextStyle(fontSize: 11),
            ),

            const SizedBox(height: 10),

            // Button to retrieve or refresh weather information.
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _loadWeather,
                icon: const Icon(Icons.my_location),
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
