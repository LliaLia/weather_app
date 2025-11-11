import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../utils/constants.dart';

class HourlyForecastChart extends StatefulWidget {
  const HourlyForecastChart({Key? key}) : super(key: key);

  @override
  State<HourlyForecastChart> createState() => _HourlyForecastChartState();
}

class _HourlyForecastChartState extends State<HourlyForecastChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final hourly = provider.hourlyForecast;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Forecast Cuaca', style: AppTextStyles.heading3),
            const SizedBox(height: AppDimensions.paddingMedium),
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(
                  AppDimensions.borderRadiusMedium,
                ),
                border: Border.all(
                  color: AppColors.dividerColor,
                  width: 1,
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    hourly.length,
                    (index) => _HourlyItem(
                      hour: hourly[index].hour,
                      temperature: hourly[index].temperature,
                      precipitation: hourly[index].precipitation,
                      weather: hourly[index].weather,
                      index: index,
                      totalItems: hourly.length,
                      animation: _controller,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HourlyItem extends StatelessWidget {
  final String hour;
  final double temperature;
  final int precipitation;
  final String weather;
  final int index;
  final int totalItems;
  final AnimationController animation;

  const _HourlyItem({
    required this.hour,
    required this.temperature,
    required this.precipitation,
    required this.weather,
    required this.index,
    required this.totalItems,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    final delayedAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: animation,
        curve: Interval(
          (index / totalItems),
          ((index + 1) / totalItems),
          curve: Curves.easeOut,
        ),
      ),
    );

    return AnimatedBuilder(
      animation: delayedAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - delayedAnimation.value)),
          child: Opacity(
            opacity: delayedAnimation.value,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingSmall,
              ),
              child: Column(
                children: [
                  Text(hour, style: AppTextStyles.bodySmall),
                  const SizedBox(height: AppDimensions.paddingSmall),
                  Text(
                    weather == 'rainy' ? '🌧️' : '⛅',
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(height: AppDimensions.paddingSmall),
                  Text(
                    '${temperature.toInt()}°',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingSmall),
                  Container(
                    width: 30,
                    height: 3,
                    decoration: BoxDecoration(
                      color: _getPrecipitationColor(precipitation),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingSmall),
                  Text('$precipitation%', style: AppTextStyles.caption),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getPrecipitationColor(int value) {
    if (value < 20) return AppColors.accentGreen;
    if (value < 40) return AppColors.accentYellow;
    return AppColors.accentRed;
  }
}