import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_input.dart';

class PredictionApiService {
  static const String baseUrl = "http://192.168.100.7:8000";

  static Future<List<double>> predictWeek(WeatherInput input) async {
    final response = await http.post(
      Uri.parse("$baseUrl/predict_week"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(input.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<double>.from(data["week_prediction"]);
    } else {
      throw Exception("Prediction failed");
    }
  }

  static Future<String> fetchShapImage(WeatherInput input) async {
    final response = await http.post(
      Uri.parse("$baseUrl/shap"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(input.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return "$baseUrl${data["shap_image_url"]}";
    } else {
      throw Exception("SHAP failed");
    }
  }
}
