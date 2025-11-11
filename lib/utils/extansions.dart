import 'package:flutter/material.dart';

extension WeatherIconExtension on String {
  String get weatherIcon {
    switch (toLowerCase()) {
      case 'sunny':
      case 'clear':
        return '☀️';
      case 'cloudy':
      case 'clouds':
        return '☁️';
      case 'partly_cloudy':
        return '⛅';
      case 'rainy':
      case 'rain':
        return '🌧️';
      case 'stormy':
      case 'thunderstorm':
        return '⛈️';
      case 'snowy':
      case 'snow':
        return '❄️';
      default:
        return '🌤️';
    }
  }

  Color get severityColor {
    switch (toLowerCase()) {
      case 'good':
        return const Color(0xFF4CAF50);    // Hijau
      case 'neutral':
        return const Color(0xFFFFC107);   // Kuning
      case 'bad':
        return const Color(0xFFE53935);   // Merah
      default:
        return const Color(0xFF2196F3);   // Biru
    }
  }
}

extension TemperatureExtension on double {
  String get toTempString => '${toStringAsFixed(0)}°';
}

extension IntExtension on int {
  String get toTempString => '$this°';
}