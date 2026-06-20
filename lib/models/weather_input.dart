class WeatherInput {
  final double tmin;
  final double humidity;
  final double pressure;
  final double wspd;
  final int rainfallIntensity;

  WeatherInput({
    required this.tmin,
    required this.humidity,
    required this.pressure,
    required this.wspd,
    required this.rainfallIntensity,
  });

  Map<String, dynamic> toJson() {
    return {
      "tmin": tmin,
      "humidity": humidity,
      "pressure": pressure,
      "wspd": wspd,
      "rainfall_intensity": rainfallIntensity,
    };
  }
  static WeatherInput fromJson(Map<String, dynamic> json) {
    return WeatherInput(
      tmin: json["tmin"],
      humidity: json["humidity"],
      pressure: json["pressure"],
      wspd: json["wspd"],
      rainfallIntensity: json["rainfall_intensity"],
    );
  }
}
