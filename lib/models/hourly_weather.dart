class HourlyWeather {
  final String hour;
  final double temperature;
  final String weather;
  final int precipitation;

  HourlyWeather({
    required this.hour,
    required this.temperature,
    required this.weather,
    required this.precipitation,
  });

  factory HourlyWeather.fromJson(Map<String, dynamic> json) {
    return HourlyWeather(
      hour: json['hour'] ?? '00:00',
      temperature: (json['temperature'] ?? 0).toDouble(),
      weather: json['weather'] ?? 'sunny',
      precipitation: json['precipitation'] ?? 0,
    );
  }
}