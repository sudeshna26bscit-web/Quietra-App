import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../state/noise_log_store.dart';
import '../theme/quietra_theme.dart';

class WeeklyActivityChart extends StatelessWidget {
  const WeeklyActivityChart({
    super.key,
    required this.buckets,
  });

  final List<DailyLogBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final maxTotal = buckets.fold<int>(
      2,
      (current, b) => math.max(current, b.total),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: buckets.map((bucket) {
              final quietRatio = bucket.quietHoursCount / maxTotal;
              final dayRatio = bucket.daytimeCount / maxTotal;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (bucket.total > 0)
                        Text(
                          '${bucket.total}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: QuietraColors.inkMuted,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Flexible(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final trackHeight = constraints.maxHeight;
                            final quietH = trackHeight * quietRatio;
                            final dayH = trackHeight * dayRatio;
                            return Container(
                              width: 22,
                              height: trackHeight,
                              alignment: Alignment.bottomCenter,
                              decoration: BoxDecoration(
                                color: QuietraColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (dayH > 0)
                                      Container(
                                        width: 22,
                                        height: dayH,
                                        color: QuietraColors.amber.withAlpha(204),
                                      ),
                                    if (quietH > 0)
                                      Container(
                                        width: 22,
                                        height: quietH,
                                        color: QuietraColors.primary,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        bucket.label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: QuietraColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        const Row(
          children: [
            _LegendDot(color: QuietraColors.primary, label: 'Quiet hours'),
            SizedBox(width: 16),
            _LegendDot(color: QuietraColors.amber, label: 'Daytime'),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: QuietraColors.inkMuted,
          ),
        ),
      ],
    );
  }
}
