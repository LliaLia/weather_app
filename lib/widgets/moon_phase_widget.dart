import 'package:flutter/material.dart';
import '../utils/constants.dart';

class MoonPhaseWidget extends StatelessWidget {
  const MoonPhaseWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLarge),
        border: Border.all(
          color: AppColors.dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Fase Bulan', style: AppTextStyles.heading3),
          const SizedBox(height: AppDimensions.paddingLarge),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: '89',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          TextSpan(
                            text: '%',
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingSmall),
                    const Text('Fase bulan', style: AppTextStyles.bodySmall),
                    const SizedBox(height: AppDimensions.paddingSmall),
                    const Text(
                      'Waktu bulan purnama b...',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentYellow,
                    width: 2,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.darkBg,
                      ),
                    ),
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            // ignore: deprecated_member_use
                            AppColors.accentYellow.withOpacity(0.8),
                            // ignore: deprecated_member_use
                            AppColors.accentYellow.withOpacity(0.2),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingLarge),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MoonPhaseInfo(label: 'Sunrise', time: '05:48'),
              _MoonPhaseInfo(label: 'Sunset', time: '18:17'),
              _MoonPhaseInfo(label: 'Moonrise', time: '21:21'),
              _MoonPhaseInfo(label: 'Moonset', time: '09:13'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoonPhaseInfo extends StatelessWidget {
  final String label;
  final String time;

  const _MoonPhaseInfo({
    required this.label,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(time, style: AppTextStyles.bodyMedium),
      ],
    );
  }
}