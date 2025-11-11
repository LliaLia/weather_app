import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../providers/weather_provider.dart';
import '../utils/constants.dart';

// --- Custom Chart for Pressure ---
class PressureCurve extends StatelessWidget {
  final List<double> points;
  const PressureCurve({Key? key, this.points = const [1004, 1006, 1007]}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 30),
      painter: _CurvePainter(points: points),
    );
  }
}

class _CurvePainter extends CustomPainter {
  final List<double> points;
  _CurvePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = Colors.lightBlueAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final path = Path();
    final dx = size.width / (points.length - 1);
    final minY = points.reduce(min);
    final maxY = points.reduce(max);
    for (int i = 0; i < points.length; ++i) {
      final x = i * dx;
      final y = size.height - (points[i] - minY) / (maxY - minY + 1) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CurvePainter old) => old.points != points;
}

// --- Custom Sunrise/Sunset Chart ---
class SunriseChart extends StatelessWidget {
  final DateTime sunrise;
  final DateTime sunset;
  const SunriseChart({
    required this.sunrise,
    required this.sunset,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 32),
      painter: _SunCurvePainter(),
    );
  }
}

class _SunCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintArc = Paint()
      // ignore: deprecated_member_use
      ..color = Colors.orange.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    final rect = Rect.fromLTRB(10, size.height-15, size.width-10, 5);
    canvas.drawArc(rect, pi, pi, false, paintArc);
  }

  @override
  bool shouldRepaint(_SunCurvePainter old) => false;
}

// --- Detail Weather Grid Widget ---
class WeatherDetailGrid extends StatelessWidget {
  const WeatherDetailGrid({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>().currentWeather;
    if (weather == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Dummy chart data for pressure & others (replace with your actual series if available)
    final dummyPressure = [1004.0, 1005.5, weather.pressure.toDouble()];

    final now = DateTime.now();
    final sunrise = DateTime(now.year, now.month, now.day, 5, 48);
    final sunset = DateTime(now.year, now.month, now.day, 18, 17);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Detail cuaca',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(width: 10),
            Text(
              "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}",
              style: AppTextStyles.bodySmall,
            )
          ],
        ),
        const SizedBox(height: AppDimensions.paddingMedium),
        GridView(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // Temperatur chart
            _DetailCard(
              title: "Temperatur",
              mainValue: "${weather.temperature.toStringAsFixed(1)}°",
              icon: Icons.thermostat,
              info: [
                Text("Stabil pada nilai ${weather.temperature.toStringAsFixed(1)}°.", style: AppTextStyles.caption),
              ],
            ),
            _DetailCard(
              title: "Terasa seperti",
              mainValue: "${weather.feelsLike.toStringAsFixed(1)}°",
              icon: Icons.device_thermostat,
              info: const [
                Text("Terasa lebih hangat daripada suhu sebenarnya karena kelembapan.", style: AppTextStyles.caption),
              ],
            ),
            _DetailCard(
              title: "Hamparan Awan",
              mainValue: "${weather.cloudiness}%",
              icon: Icons.cloud,
              info: const [Text("Sebagian langit berawan saat ini.", style: AppTextStyles.caption)],
            ),
            _DetailCard(
              title: "Curah Hujan",
              mainValue: "${weather.rainCm.toStringAsFixed(2)} cm",
              icon: Icons.grain,
              info: const [Text("Hujan lebat dalam 24 jam ke depan.", style: AppTextStyles.caption)],
            ),
            _DetailCard(
              title: "Angin",
              mainValue: "${weather.windSpeedKmh.toStringAsFixed(1)} km/j",
              icon: Icons.air,
              info: [Text("Stabil dengan rata-rata ${weather.windSpeedKmh.toStringAsFixed(1)} km/j.", style: AppTextStyles.caption)],
            ),
            _DetailCard(
              title: "Kelembapan",
              mainValue: "${weather.humidity}%",
              icon: Icons.water_drop,
              info: const [Text("Meningkat hingga puncak pada malam.", style: AppTextStyles.caption)],
            ),
            _DetailCard(
              title: "UV",
              mainValue: weather.uvi?.toStringAsFixed(1) ?? "-",
              icon: Icons.wb_sunny,
              info: const [
                Text("Tingkat UV saat ini.", style: AppTextStyles.caption),
              ],
            ),
            // Tekanan dengan custom chart
            _DetailCard(
              title: "Tekanan",
              mainValue: "${weather.pressure} hPa",
              icon: Icons.speed,
              chartChild: PressureCurve(points: dummyPressure),
              info: const [
                Text("Turun perlahan. Perkiraan naik 3 jam lagi.", style: AppTextStyles.caption),
              ],
            ),
            _DetailCard(
              title: "Jarak Pandang",
              mainValue: "${weather.visibilityKm.toStringAsFixed(1)} km",
              icon: Icons.remove_red_eye,
              info: const [
                Text("Visibilitas saat ini sangat baik.", style: AppTextStyles.caption),
              ],
            ),
            // SUNRISE/SUNSET
            _DetailCard(
              title: "Matahari",
              mainValue: "${sunrise.hour.toString().padLeft(2, '0')}:${sunrise.minute.toString().padLeft(2, '0')} - ${sunset.hour.toString().padLeft(2, '0')}:${sunset.minute.toString().padLeft(2, '0')}",
              icon: Icons.wb_sunny,
              chartChild: SunriseChart(sunrise: sunrise, sunset: sunset),
              info: const [Text("12 jam 28 menit terbit.", style: AppTextStyles.caption)],
            ),
            // Tambahkan Moon curve dsb semisal moon phase jika punya data
          ],
        ),
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final String mainValue;
  final IconData icon;
  final List<Widget> info;
  final Widget? chartChild;

  const _DetailCard({
    required this.title,
    required this.mainValue,
    required this.icon,
    this.info = const [],
    this.chartChild,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.darkCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.accentBlue, size: 26),
            const SizedBox(height: 4),
            if (chartChild != null)
              SizedBox(height: 32, width: double.infinity, child: chartChild!),
            Text(mainValue, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
            const SizedBox(height: 4),
            Text(title, style: AppTextStyles.caption),
            const SizedBox(height: 8),
            ...info,
          ],
        ),
      ),
    );
  }
}
