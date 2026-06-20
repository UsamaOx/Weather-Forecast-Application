import 'package:flutter/material.dart';
import '../models/weather_input.dart';
import '../services/weather_api_service.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCity = "Lahore";
  bool loading = true;
  Map<String, dynamic>? weatherData;

  final cities = ["Lahore", "Karachi", "Islamabad", "Peshawar", "Quetta"];

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    setState(() => loading = true);

    try {
      weatherData = await WeatherApiService.fetchLiveWeather(selectedCity);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to fetch weather")),
        );
      }
    }

    setState(() => loading = false);
  }

  void predict() {
    final input = WeatherInput(
      tmin: weatherData!["tmin"],
      humidity: weatherData!["humidity"].toDouble(),
      pressure: weatherData!["pressure"].toDouble(),
      wspd: weatherData!["wspd"].toDouble(),
      rainfallIntensity: weatherData!["rainfall_intensity"],
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(input: input),
      ),
    );
  }

  Widget weatherCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(value,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Weather Prediction"),
        centerTitle: true,
        backgroundColor: cs.surface,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// City Selector
            Text("Select City",
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: cs.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCity,
                  isExpanded: true,
                  items: cities
                      .map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(c),
                  ))
                      .toList(),
                  onChanged: (v) {
                    selectedCity = v!;
                    fetchWeather();
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            /// Weather Cards
            weatherCard("Min Temperature",
                "${weatherData!["tmin"]} °C", Icons.thermostat, Colors.red),

            weatherCard("Humidity",
                "${weatherData!["humidity"]} %", Icons.water_drop, Colors.blue),

            weatherCard("Pressure",
                "${weatherData!["pressure"]} hPa", Icons.speed, Colors.orange),

            weatherCard("Wind Speed",
                "${weatherData!["wspd"]} m/s", Icons.air, Colors.green),

            const Spacer(),

            /// Predict Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                icon: const Icon(Icons.auto_graph),
                label: const Text("Predict Next Week"),
                onPressed: predict,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
