import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../utils/constants.dart';

class DailyForecastList extends StatelessWidget {
  const DailyForecastList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final daily = provider.dailyForecast;

        // Null & empty handling
        if (daily.isEmpty) {
          return const Text("Tidak ada data prakiraan harian.");
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Prakiraan 5 Hari', style: AppTextStyles.heading3),
            const SizedBox(height: AppDimensions.paddingMedium),
            ...List.generate(
              daily.length,
              (index) => Padding(
                padding: const EdgeInsets.only(
                  bottom: AppDimensions.paddingSmall,
                ),
                child: _DailyForecastCard(
                  day: daily[index].day,
                  high: daily[index].high,
                  low: daily[index].low,
                  icon: daily[index].icon,
                  weather: daily[index].weather,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DailyForecastCard extends StatefulWidget {
  final String day;
  final int high;
  final int low;
  final String icon;
  final String weather;

  const _DailyForecastCard({
    required this.day,
    required this.high,
    required this.low,
    required this.icon,
    required this.weather,
  });

  @override
  State<_DailyForecastCard> createState() => _DailyForecastCardState();
}

class _DailyForecastCardState extends State<_DailyForecastCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _controller.forward(),
      onExit: (_) => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: 1 + (0.02 * _controller.value),
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: AppColors.darkCard.withOpacity(
                  0.7 + (0.3 * _controller.value),
                ),
                borderRadius: BorderRadius.circular(
                  AppDimensions.borderRadiusMedium,
                ),
                border: Border.all(
                  // ignore: deprecated_member_use
                  color: AppColors.dividerColor.withOpacity(
                    0.3 + (0.7 * _controller.value),
                  ),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.day, style: AppTextStyles.bodyLarge),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.high}° / ${widget.low}°',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                  Text(widget.icon, style: const TextStyle(fontSize: 32)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}