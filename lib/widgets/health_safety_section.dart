import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../utils/constants.dart';

/// Helper function untuk mendapatkan color dari severity
Color _getSeverityColor(String severity) {
  switch (severity.toLowerCase()) {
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

class HealthSafetySection extends StatelessWidget {
  const HealthSafetySection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(
      builder: (context, provider, _) {
        final healthSafety = provider.healthSafety;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kesehatan dan Keselamatan', style: AppTextStyles.heading3),
            const SizedBox(height: AppDimensions.paddingMedium),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: healthSafety.length,
              itemBuilder: (context, index) {
                final item = healthSafety[index];
                return _HealthSafetyCard(
                  activity: item.activity,
                  status: item.status,
                  icon: item.icon,
                  severity: item.severity,
                  index: index,
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _HealthSafetyCard extends StatefulWidget {
  final String activity;
  final String status;
  final String icon;
  final String severity;
  final int index;

  const _HealthSafetyCard({
    required this.activity,
    required this.status,
    required this.icon,
    required this.severity,
    required this.index,
  });

  @override
  State<_HealthSafetyCard> createState() => _HealthSafetyCardState();
}

class _HealthSafetyCardState extends State<_HealthSafetyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    Future.delayed(Duration(milliseconds: widget.index * 100), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    /// Ambil color dari helper function
    final severityColor = _getSeverityColor(widget.severity);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(30 * (1 - animation.value), 0),
          child: Opacity(
            opacity: animation.value,
            child: Padding(
              padding: const EdgeInsets.only(
                bottom: AppDimensions.paddingSmall,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.borderRadiusMedium,
                  ),
                  border: Border.all(
                    /// ✅ LINE 111: Pakai severityColor dari helper function
                    // ignore: deprecated_member_use
                    color: severityColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(widget.icon, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: AppDimensions.paddingMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.activity, style: AppTextStyles.bodyMedium),
                          const SizedBox(height: 4),
                          Text(
                            widget.status,
                            style: TextStyle(
                              fontSize: 12,
                              /// ✅ LINE 129: Pakai severityColor dari helper function
                              color: severityColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        /// ✅ LINE 140: Pakai severityColor dari helper function
                        color: severityColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}