import 'package:flutter/material.dart';
import '../models/weather_input.dart';
import '../models/weather_output.dart';
import '../services/location_service.dart';
import 'result_screen.dart';
import '../services/weather_api_service.dart';


class Home1 extends StatefulWidget {
  const Home1({super.key});

  @override
  State<Home1> createState() => _Home1State();
}

class _Home1State extends State<Home1> {
  WeatherInput? liveWeather;
  String? city;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadWeather();
  }

  Future<void> loadWeather() async {
    try {
      setState(() => loading = true);

      city = await getCurrentCityWeb();
      print("City: $city");
      final data = await fetchLiveWeather(city!);
      liveWeather = WeatherInput.fromJson(data);

      setState(() => loading = false);
    } catch (e) {
      setState(() {

        error = "Failed to load weather data $city";
        loading = false;
      });
    }
  }

  void goToPrediction() {
    if (liveWeather == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(input: liveWeather!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Weather"),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
          : Center(
            child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
            children: [
              Text(
                city ?? "",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 60),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(

                  children: [
                    _infoCard( "${liveWeather!.tmin} °C", Icons.thermostat),
                    SizedBox(width: 10,),
                    _infoCard( "${liveWeather!.humidity} %", Icons.water_drop),
                    SizedBox(width: 10,),
                    _infoCard("${liveWeather!.pressure} hPa", Icons.compress),
                    SizedBox(width: 10,),
                    _infoCard("${liveWeather!.wspd} m/s", Icons.air),

                  ],
                ),
              ),
            ],
                    ),
                  ),
          ),
    );
  }

  Widget _infoCard( String value, IconData icon) {
    return Container(
      width: 100,
      height: 100,
      color: Colors.black38,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
              SizedBox(height: 8,),
              Icon(icon, color: Colors.white),
            const SizedBox(height: 8),
            Text(value),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

}
