
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  Future<Map<String, dynamic>> getWeather(
      double latitude,
      double longitude,
      ) async {
    // Build the API URL using the user's current location.
    final url = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
        'temperature_2m,apparent_temperature,weather_code,wind_speed_10m',
        'timezone': 'auto',
      },
    );

    // Send an HTTP request to the weather API.
    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 15));

    // Check if the request was successful.
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Map<String, dynamic>.from(data['current']);
    } else {
      throw Exception('Failed to retrieve weather.');
    }
  }

  // Convert weather codes into readable descriptions.
  String getWeatherDescription(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1) return 'Mainly clear';
    if (code == 2) return 'Partly cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Foggy';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rainy';
    if (code >= 71 && code <= 77) return 'Snowy';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code == 85 || code == 86) return 'Snow showers';
    if (code >= 95 && code <= 99) return 'Thunderstorm';

    return 'Unknown weather';
  }
}
