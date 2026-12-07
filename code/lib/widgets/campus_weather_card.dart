import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Loads and displays weather separately from Home's shared academic data.
class CampusWeatherCard extends StatefulWidget {
  // Create the weather card without requiring any additional parameters.
  const CampusWeatherCard({super.key});

  @override
  State<CampusWeatherCard> createState() => _CampusWeatherCardState();
}

class _CampusWeatherCardState extends State<CampusWeatherCard> {
  // Store the weather request so the UI can respond to its loading and result states.
  late Future<_CampusWeather> _weather;

  @override
  void initState() {
    super.initState();

    // Start once, rather than sending a request every time Home rebuilds.
    _weather = _fetchWeather();
  }

  // Request the latest weather information from the Open-Meteo API.
  Future<_CampusWeather> _fetchWeather() async {
    // Fixed North campus coordinates; no device location permission is needed.
    final Uri url = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '43.945',
      'longitude': '-78.896',
      'current': 'temperature_2m,weather_code',
      'temperature_unit': 'celsius',
      'timezone': 'UTC',
    });

    // Create an HTTP client to send the weather request.
    final http.Client client = http.Client();

    try {
      // A timeout prevents an endless loading indicator.
      final http.Response response = await client
          .get(url)
          .timeout(const Duration(seconds: 12));

      // Stop processing if the API does not return a successful response.
      if (response.statusCode != 200) {
        throw StateError('Weather service unavailable');
      }

      // Decode the JSON response into a map of weather data.
      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      // Extract the current weather information from the response.
      final Map<String, dynamic> current =
          data['current'] as Map<String, dynamic>;

      // Convert the returned temperature into a double for display.
      final double temperature = (current['temperature_2m'] as num).toDouble();

      // Reject invalid temperature values before displaying them.
      if (!temperature.isFinite) {
        throw const FormatException('Invalid temperature');
      }

      // The request uses UTC. Convert the returned time to the device's timezone.
      final DateTime updatedAt = DateTime.parse('${current['time']}Z')
          .toLocal();

      // Return the processed weather information as a CampusWeather object.
      return _CampusWeather(
        temperature: temperature,
        code: current['weather_code'] as int,
        updatedAt: updatedAt,
      );
    } finally {
      // Close the HTTP client whether the request succeeds or fails.
      client.close();
    }
  }

  // Send a new weather request when the user taps Refresh or Retry.
  void _refresh() {
    setState(() {
      _weather = _fetchWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve the app's colour scheme for the weather card.
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),

        // Update the displayed content based on the weather request's state.
        child: FutureBuilder<_CampusWeather>(
          future: _weather,
          builder: (context, snapshot) {
            // Loading state: show an indicator while waiting for the API response.
            if (snapshot.connectionState != ConnectionState.done) {
              return const Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Loading campus weather',
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(child: Text('Loading campus weather…')),
                ],
              );
            }

            // Network or response errors show a useful message and Retry.
            if (snapshot.hasError || !snapshot.hasData) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Weather is unavailable. '
                    'Check your connection and try again.',
                  ),
                  const SizedBox(height: 8),

                  // Allow the user to retry the request after an error.
                  TextButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              );
            }

            // Successful response.
            // Retrieve the weather data returned by the completed request.
            final _CampusWeather weather = snapshot.data!;

            // Format the update time using the device's preferred time format.
            final String updatedTime = TimeOfDay.fromDateTime(weather.updatedAt)
                .format(context);

            // Format the update date for display.
            final String updatedDate =
                '${weather.updatedAt.day}/'
                '${weather.updatedAt.month}/'
                '${weather.updatedAt.year}';

            // Display the campus name, temperature, conditions and update time.
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ontario Tech · North campus',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),

                // Display the temperature rounded to one decimal place.
                Text(
                  '${weather.temperature.toStringAsFixed(1)} °C',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),

                // Show a readable description of the current weather conditions.
                Text(weather.description),
                const SizedBox(height: 12),

                // Indicate when the weather information was last updated.
                Text(
                  'Updated $updatedDate at $updatedTime',
                  style: Theme.of(context).textTheme.bodySmall,
                ),

                // Credit the external source providing the weather information.
                const Text('Weather data: Open-Meteo'),
                const SizedBox(height: 8),

                // Let the user manually request updated weather information.
                TextButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Holds the weather values returned by the web service.
class _CampusWeather {
  // Create an object containing the temperature, weather code and update time.
  const _CampusWeather({
    required this.temperature,
    required this.code,
    required this.updatedAt,
  });

  // Temperature returned by the API in degrees Celsius.
  final double temperature;

  // WMO weather code used to identify the current conditions.
  final int code;

  // Local date and time when the weather information was recorded.
  final DateTime updatedAt;

  // Translate WMO weather codes into readable conditions.
  String get description {
    // Match the API's weather code to a user-friendly description.
    switch (code) {
      case 0:
        return 'Clear sky';
      case 1:
        return 'Mainly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 56:
      case 57:
        return 'Freezing drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing rain';
      case 71:
      case 73:
      case 75:
      case 77:
        return 'Snow';
      case 80:
      case 81:
      case 82:
        return 'Rain showers';
      case 85:
      case 86:
        return 'Snow showers';
      case 95:
      case 96:
      case 99:
        return 'Thunderstorm';
      default:
        // Use a general description for codes not explicitly handled above.
        return 'Current conditions';
    }
  }
}
