import 'dart:convert';

import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> fetchLiveWeather(String city) async {
  const apiKey = "2b743733bd4c41810636c71c070556ad";

  final url = Uri.parse(
    "https://api.openweathermap.org/data/2.5/weather"
    "?q=$city,PK&appid=$apiKey&units=metric",
  );

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    return {
      "tmin": data["main"]["temp_min"],
      "humidity": data["main"]["humidity"],
      "pressure": data["main"]["pressure"],
      "wspd": data["wind"]["speed"],
      "rainfall_intensity": 0,
    };
  } else {
    throw Exception("Failed to fetch live weather");
  }
}
