import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/weather_model.dart';
import '../models/daily_weather.dart';
import '../models/hourly_weather.dart';
import '../models/health_safety_model.dart';

class WeatherProvider extends ChangeNotifier {
  // Inisialisasi dengan data default, agar _selalu tampil_ di awal aplikasi
  WeatherModel? _currentWeather = WeatherModel(
    city: 'Badung',
    country: 'ID',
    temperature: 22.2,
    feelsLike: 23.1,
    weatherDescription: 'Hujan berintensitas tinggi',
    tempMin: 22.2,
    humidity: 100,
    windSpeedKmh: 3.5,
    cloudiness: 100,
    pressure: 1012,
    uvi: null,
    visibilityKm: 10.0,
    rainCm: 0.75,
    icon: '10d',
  );

  bool _isLoading = false;
  String? _error;

  // --- DAILY: 7 hari Senin - Minggu ---
  static List<String> hariIndo = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jum\'at', 'Sabtu', 'Minggu'
  ];
  final List<DailyWeather> _dailyForecast = List.generate(
    7,
    (i) => DailyWeather(
      day: hariIndo[i],
      high: 26 + i,
      low: 20 + (i % 3),
      icon: i % 2 == 0 ? '⛅' : '🌧️',
      weather: i % 2 == 0 ? 'berawan' : 'hujan',
    ),
  );

  // --- HOURLY: 24 jam 01:00 - 24:00 ---
  final List<HourlyWeather> _hourlyForecast = List.generate(
    24,
    (i) {
      String jam = '${(i + 1).toString().padLeft(2, '0')}:00';
      return HourlyWeather(
        hour: jam,
        temperature: 22 + (i % 6),
        precipitation: (i * 3) % 60,
        weather: (i % 4 == 0) ? 'hujan' : (i % 4 == 2) ? 'berawan' : 'cerah',
      );
    }
  );

  // --- Health Safety dummy ---
  final List<HealthSafetyItem> _healthSafety = [
    HealthSafetyItem(activity: 'Payung', status: 'Perlu', icon: '☂️', severity: 'bad'),
    HealthSafetyItem(activity: 'Indeks UV', status: 'Sedang', icon: '☀️', severity: 'neutral'),
  ];

  WeatherModel? get currentWeather => _currentWeather;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<DailyWeather> get dailyForecast => _dailyForecast;
  List<HourlyWeather> get hourlyForecast => _hourlyForecast;
  List<HealthSafetyItem> get healthSafety => _healthSafety;

  // Tetap bisa API, data utama tidak pernah null!
  Future<void> fetchWeather(String city, String countryCode) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final url =
          "https://api.openweathermap.org/data/2.5/weather?q=$city,$countryCode&appid=405534db3874c929f5c4ea9632697d5d&units=metric&lang=id";
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        _currentWeather = WeatherModel.fromJson(jsonData);
        _error = null;
      } else {
        _error = "Gagal mengambil data cuaca.";
      }
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  void updateLocation(String city, String countryCode) {
    fetchWeather(city, countryCode);
  }
}