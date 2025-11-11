class DailyWeather {
  final String day;
  final int high;
  final int low;
  final String weather;
  final String icon;

  DailyWeather({
    required this.day,
    required this.high,
    required this.low,
    required this.weather,
    required this.icon,
  });

  factory DailyWeather.fromJson(Map<String, dynamic> json) {
    return DailyWeather(
      day: json['day'] ?? 'Today',
      high: json['high'] ?? 0,
      low: json['low'] ?? 0,
      weather: json['weather'] ?? 'clear',
      icon: json['icon'] ?? '☀️',
    );
  }
}