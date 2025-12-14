import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../core/app_colors.dart';

class PercentageCircle extends StatelessWidget {
  final double percent; // 0..100
  final double size;
  final String label;
  final Color? progressColor;

  const PercentageCircle({
    Key? key,
    required this.percent,
    this.size = 96,
    this.label = '',
    this.progressColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final normalized = (percent.clamp(0, 100)) / 100;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularPercentIndicator(
          radius: size / 2,
          lineWidth: size * 0.12,
          percent: normalized,
          animation: true,
          animateFromLastPercent: true,
          circularStrokeCap: CircularStrokeCap.round,
          progressColor: progressColor ?? AppColors.primary,
          backgroundColor: AppColors.softGray,
          center: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${percent.toStringAsFixed(0)}%',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (label.isNotEmpty)
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
