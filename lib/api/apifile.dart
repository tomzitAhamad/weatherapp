import 'dart:convert';
import 'package:http/http.dart' as http;

class Apifile {
  Future<Map<String, dynamic>> callApi(double lat, double lon) async {
    final url =
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,weather_code,wind_speed_10m'
        '&hourly=temperature_2m,weather_code,wind_speed_10m'
        '&daily=temperature_2m_max,temperature_2m_min,sunrise,sunset'
        '&forecast_days=10&timezone=Asia%2FDhaka';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception("Failed to load weather data (${response.statusCode})");
    }

    final data = jsonDecode(response.body);
    return data;
  }
}
