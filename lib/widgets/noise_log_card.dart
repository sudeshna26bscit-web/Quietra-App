import 'package:flutter/material.dart';
import '../models/noise_log.dart';
import '../theme/quietra_theme.dart';

class NoiseLogCard extends StatelessWidget {
  const NoiseLogCard({
    super.key,
    required this.log,
    required this.onTap,
  });

  final NoiseLog log;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: log.category.accentColor.withAlpha(31),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      log.category.icon,
                      color: log.category.accentColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                log.category.label,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: QuietraColors.ink,
                                ),
                              ),
                            ),
                            _StatusBadge(status: log.status),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${log.location} · ${Formatters.shortDate(log.timestamp)}, ${Formatters.timeFromDate(log.timestamp)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: QuietraColors.inkMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: log.intensity / 10,
                        minHeight: 7,
                        backgroundColor: QuietraColors.surfaceMuted,
                        valueColor: AlwaysStoppedAnimation<Color>(log.intensityColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${log.intensityLabel} (~${log.estimatedDb} dB)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: log.intensityColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _InfoPill(
                    icon: Icons.schedule_rounded,
                    label: log.durationLabel,
                  ),
                  _InfoPill(
                    icon: Icons.balance_rounded,
                    label: log.context.label,
                  ),
                  if (log.isQuietHours)
                    const _InfoPill(
                      icon: Icons.nightlight_round,
                      label: 'Quiet Hours',
                      color: QuietraColors.primaryDark,
                      background: QuietraColors.primarySoft,
                    ),
                  if (log.evidence.isNotEmpty)
                    _InfoPill(
                      icon: Icons.attach_file_rounded,
                      label:
                          '${log.evidence.length} file${log.evidence.length == 1 ? '' : 's'}',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final LogStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: status.color,
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    this.color = QuietraColors.inkMuted,
    this.background = QuietraColors.surfaceMuted,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
