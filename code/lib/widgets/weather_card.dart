
import 'package:flutter/material.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import 'package:geocoding/geocoding.dart';

class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  final LocationService _locationService = LocationService();
  final WeatherService _weatherService = WeatherService();
  final Geocoding _geocoding = Geocoding();

  Map<String, dynamic>? _weather;
  bool _isLoading = false;
  String? _error;
  String _locationName = 'Current location';

  Future<void> _loadWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _weather = null;
    });

    try {
      // Retrieve the device's current location.
      final position =
      await _locationService.getCurrentLocation();
      String locationName =
          '${position.latitude.toStringAsFixed(3)}, '
          '${position.longitude.toStringAsFixed(3)}';

      try {
        final placemarks = await _geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          final parts = [
            place.locality,
            place.administrativeArea,
          ].whereType<String>()
              .where((part) => part.isNotEmpty)
              .toList();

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
            else if (_weather != null) ...[
              Row(
                children: [
                  Icon(
                    _getWeatherIcon(
                      _weather!['weather_code'],
                    ),
                    size: 48,
                    color: colors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 18),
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
                        Text(
                          _weatherService.getWeatherDescription(
                            _weather!['weather_code'],
                          ),
                        ),
                        Text(_locationName),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Divider(),
              Text(
                'Feels like: '
                    '${_weather!['apparent_temperature']}°C',
              ),
              const SizedBox(height: 5),
              Text(
                'Wind speed: '
                    '${_weather!['wind_speed_10m']} km/h',
              ),
              const SizedBox(height: 12),
              const Text(
                'Weather data: Open-Meteo',
                style: TextStyle(fontSize: 11),
              ),
            ] else ...[
              const Row(
                children: [
                  Icon(Icons.cloud_outlined, size: 45),
                  SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      'Get live weather based on '
                          'your current location.',
                    ),
                  ),
                ],
              ),
            ],

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: colors.error),
              ),
            ],

            const SizedBox(height: 15),

            const Text(
              'Your location is sent to Open-Meteo '
                  'to retrieve local weather.',
              style: TextStyle(fontSize: 11),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _loadWeather,
                icon: const Icon(Icons.my_location),
                label: Text(
                  _weather == null
                      ? 'Use My Location'
                      : 'Refresh Weather',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
