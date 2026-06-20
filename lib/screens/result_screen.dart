import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/weather_input.dart';
import '../widgets/weekly_line_chart.dart';

class ResultScreen extends StatefulWidget {
  final WeatherInput input;

  const ResultScreen({super.key, required this.input});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  List<double>? predictions;
  String? shapImageUrl;
  bool loading = true;
  String? errorMessage;

  final String baseUrl = "http://192.168.100.7:8000";

  final List<String> weekDays = const [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  @override
  void initState() {
    super.initState();
    fetchPredictionAndShap();
  }

  Future<void> fetchPredictionAndShap() async {
    try {
      final predictionResponse = await http.post(
        Uri.parse("$baseUrl/predict_week"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(widget.input.toJson()),
      );

      if (predictionResponse.statusCode == 200) {
        final data = jsonDecode(predictionResponse.body);
        predictions = List<double>.from(data["week_prediction"]);
      } else {
        errorMessage = "Prediction failed (${predictionResponse.statusCode})";
      }

      final shapResponse = await http.post(
        Uri.parse("$baseUrl/shap"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(widget.input.toJson()),
      );

      if (shapResponse.statusCode == 200) {
        final data = jsonDecode(shapResponse.body);
        shapImageUrl = "$baseUrl${data["shap_image_url"]}";
      } else {
        errorMessage = "SHAP generation failed (${shapResponse.statusCode})";
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    setState(() => loading = false);
  }

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget predictionCard(int index, double value) {
    int todayIndex = DateTime.now().weekday - 1;
    String dayName = weekDays[(todayIndex + index) % 7];
    bool isToday = index == 0;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 80)),
      tween: Tween(begin: 0, end: 1),
      builder: (context, animation, child) {
        return Opacity(
          opacity: animation,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - animation)),
            child: child,
          ),
        );
      },
      child: Card(
        elevation: isToday ? 4 : 0,
        color: isToday
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor:
            Theme.of(context).colorScheme.primary.withOpacity(0.2),
            child: const Icon(Icons.thermostat),
          ),
          title: Text(
            dayName,
            style: TextStyle(
              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: isToday ? const Text("Today") : null,
          trailing: Text(
            "${value.toStringAsFixed(1)} °C",
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Weekly Forecast & Insights"),
        centerTitle: true,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
            ? Center(
          child: Card(
            color: cs.errorContainer,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                errorMessage!,
                style: TextStyle(color: cs.onErrorContainer),
              ),
            ),
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Forecast
              sectionTitle("Weekly Temperature Forecast"),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: predictions!.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  return predictionCard(
                    index,
                    predictions![index],
                  );
                },
              ),

              const SizedBox(height: 32),

              /// Chart
              sectionTitle("Temperature Trend"),
              Card(
                elevation: 2,
                color: cs.surfaceVariant,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child:
                  WeeklyLineChart(predictions: predictions!),
                ),
              ),

              const SizedBox(height: 32),

              /// SHAP
              sectionTitle("Model Explanation (SHAP)"),
              if (shapImageUrl != null)
                Card(
                  elevation: 2,
                  color: cs.surfaceVariant,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Image.network(
                      shapImageUrl!,
                      loadingBuilder:
                          (context, child, progress) {
                        if (progress == null) return child;
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
