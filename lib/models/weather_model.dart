class WeatherModel {
  final String city;
  final String country;
  final double temperature;
  final double feelsLike;
  final String weatherDescription;
  final double tempMin;
  final int humidity;
  final double windSpeedKmh;
  final int cloudiness;
  final int pressure;
  final double? uvi;
  final double visibilityKm;
  final double rainCm;
  final String icon;

  WeatherModel({
    required this.city,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.weatherDescription,
    required this.tempMin,
    required this.humidity,
    required this.windSpeedKmh,
    required this.cloudiness,
    required this.pressure,
    this.uvi,
    required this.visibilityKm,
    required this.rainCm,
    required this.icon,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      city: json['name'] ?? '',
      country: json['sys']?['country'] ?? '',
      temperature: (json['main']?['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (json['main']?['feels_like'] as num?)?.toDouble() ?? 0.0,
      weatherDescription: json['weather']?[0]?['description'] ?? '',
      tempMin: (json['main']?['temp_min'] as num?)?.toDouble() ?? 0.0,
      humidity: json['main']?['humidity'] ?? 0,
      windSpeedKmh: ((json['wind']?['speed'] ?? 0) as num) * 3.6,
      cloudiness: json['clouds']?['all'] ?? 0,
      pressure: json['main']?['pressure'] ?? 0,
      uvi: null, // Isi jika pakai OneCall API
      visibilityKm: ((json['visibility'] ?? 0) as num) / 1000,
      rainCm: json.containsKey('rain') && json['rain'].containsKey('1h')
          ? ((json['rain']['1h'] as num) * 0.1)
          : 0.0,
      icon: json['weather']?[0]?['icon'] ?? '',
    );
  }
}