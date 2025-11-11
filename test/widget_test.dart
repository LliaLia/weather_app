import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/main.dart';
import 'package:weather_app/providers/weather_provider.dart';

void main() {
  group('Weather App Widget Tests', () {
    testWidgets('App loads successfully', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(),
          child: const MyApp(),
        ),
      );

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Current weather displays temperature',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(),
          child: const MyApp(),
        ),
      );

      expect(find.text('29'), findsWidgets);
    });

    testWidgets('Tab navigation works', (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(),
          child: const MyApp(),
        ),
      );

      expect(find.text('Per Jam'), findsOneWidget);
      expect(find.text('Harian'), findsOneWidget);
      expect(find.text('Prakiraan Per Jam'), findsOneWidget);
    });

    testWidgets('Weather cards render correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(),
          child: const MyApp(),
        ),
      );

      expect(find.byType(Container), findsWidgets);
    });
  });
}