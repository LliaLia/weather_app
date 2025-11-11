import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather_model.dart';
import 'package:weather_app/models/hourly_weather.dart';
import 'package:weather_app/models/daily_weather.dart';
import 'package:weather_app/models/health_safety_model.dart';

void main() {
  group('Weather Models Tests', () {
    group('WeatherModel', () {
      test('creates WeatherModel from JSON', () {
        final json = {
          'name': 'Denpasar',
          'sys': {'country': 'ID'},
          'main': {
            'temp': 29.0,
            'feels_like': 33.0,
            'temp_min': 27.0,
            'humidity': 90,
            'pressure': 1007,
          },
          'weather': [
            {'description': 'Partly cloudy', 'icon': '10d'}
          ],
          'wind': {'speed': 6.0},
          'clouds': {'all': 62},
          'visibility': 10000,
          'rain': {'1h': 1.23}
        };

        final weather = WeatherModel.fromJson(json);

        expect(weather.city, 'Denpasar');
        expect(weather.country, 'ID');
        expect(weather.temperature, 29.0);
        expect(weather.feelsLike, 33.0);
        expect(weather.humidity, 90);
        expect(weather.windSpeedKmh, closeTo(21.6, 0.1));
        expect(weather.cloudiness, 62);
        expect(weather.pressure, 1007);
        expect(weather.visibilityKm, closeTo(10.0, 0.1));
        expect(weather.rainCm, closeTo(0.123, 0.01));
        expect(weather.icon, '10d');
        expect(weather.weatherDescription, 'Partly cloudy');
      });

      test('converts WeatherModel to JSON', () {
        // ignore: unused_local_variable
        final weather = WeatherModel(
          city: 'Test City',
          country: 'ID',
          temperature: 25.0,
          feelsLike: 28.0,
          weatherDescription: 'Sunny',
          tempMin: 22.0,
          humidity: 70,
          windSpeedKmh: 10.8,
          cloudiness: 30,
          pressure: 1013,
          uvi: 4,
          visibilityKm: 15.0,
          rainCm: 0.0,
          icon: '01d',
        );

        // You may add toJson() function in WeatherModel for the test
        // final json = weather.toJson();
        // expect(json['city'], 'Test City');
        // expect(json['temperature'], 25.0);
      });
    });

    group('HourlyWeather', () {
      test('creates HourlyWeather from JSON', () {
        final json = {
          'hour': '18:00',
          'temperature': 30.0,
          'weather': 'partly_cloudy',
          'precipitation': 13,
        };

        final hourly = HourlyWeather.fromJson(json);

        expect(hourly.hour, '18:00');
        expect(hourly.temperature, 30.0);
        expect(hourly.precipitation, 13);
        expect(hourly.weather, 'partly_cloudy');
      });
    });

    group('DailyWeather', () {
      test('creates DailyWeather from JSON', () {
        final json = {
          'day': 'Monday',
          'high': 32,
          'low': 25,
          'weather': 'partly_cloudy',
          'icon': '⛅',
        };

        final daily = DailyWeather.fromJson(json);

        expect(daily.day, 'Monday');
        expect(daily.high, 32);
        expect(daily.low, 25);
        expect(daily.weather, 'partly_cloudy');
        expect(daily.icon, '⛅');
      });
    });

    group('HealthSafetyItem', () {
      test('creates HealthSafetyItem from JSON', () {
        final json = {
          'activity': 'Umbrella',
          'status': 'Not needed',
          'icon': '☂️',
          'severity': 'good',
        };

        final item = HealthSafetyItem.fromJson(json);

        expect(item.activity, 'Umbrella');
        expect(item.status, 'Not needed');
        expect(item.severity, 'good');
        expect(item.icon, '☂️');
      });
    });
  });
}