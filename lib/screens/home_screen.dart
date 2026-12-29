import 'package:flutter/material.dart';
import '../models/noise_log.dart';
import '../state/noise_log_store.dart';
import '../theme/quietra_theme.dart';
import '../widgets/noise_log_card.dart';
import '../widgets/quietra_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onOpenLogForm,
    required this.onOpenLogsTab,
    required this.onSelectLog,
  });

  final NoiseLogStore store;
  final VoidCallback onOpenLogForm;
  final VoidCallback onOpenLogsTab;
  final ValueChanged<NoiseLog> onSelectLog;

  @override
  Widget build(BuildContext context) {
    final isQuiet = store.isCurrentlyQuietHours;
    final recentLogs = store.logs.take(3).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          toolbarHeight: 74,
          title: const Row(
            children: [
              QuietraLogo(size: 40),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Quietra',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: QuietraColors.ink,
                    ),
                  ),
                  Text(
                    'Manage neighbourhood noise log fairly',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: QuietraColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Quiet Hours Status Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [QuietraColors.primary, QuietraColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(41),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isQuiet
                                    ? Icons.nightlight_round
                                    : Icons.wb_sunny_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isQuiet ? 'Quiet Hours Active' : 'Daytime Hours',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      store.quietHours.formatWindow(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isQuiet
                          ? 'Keep volume gentle. Any noise logged now is automatically tagged for quiet-hours context.'
                          : 'Standard neighbourhood hours. Context notes help distinguish necessary daytime work.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Colors.white.withAlpha(224),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: onOpenLogForm,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: QuietraColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text(
                        'Log a Noise Event',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Summary metrics grid
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Total Logs',
                      value: '${store.totalLogs}',
                      icon: Icons.fact_check_outlined,
                      accent: QuietraColors.slate,
                      accentSoft: QuietraColors.slateSoft,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Resolved',
                      value: '${store.resolvedCount}',
                      icon: Icons.check_circle_outline_rounded,
                      accent: QuietraColors.calm,
                      accentSoft: QuietraColors.calmSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Quiet Hours',
                      value: '${store.quietHoursLogsCount}',
                      icon: Icons.nightlight_outlined,
                      accent: QuietraColors.primaryDark,
                      accentSoft: QuietraColors.primarySoft,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Avg. Level',
                      value: store.averageEstimatedDb > 0
                          ? '~${store.averageEstimatedDb} dB'
                          : '—',
                      icon: Icons.graphic_eq_rounded,
                      accent: QuietraColors.amber,
                      accentSoft: QuietraColors.amberSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent Logs Header
              Row(
                children: [
                  const Text(
                    'Recent Activity',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: QuietraColors.ink,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: onOpenLogsTab,
                    child: const Text(
                      'View all',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: QuietraColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (recentLogs.isEmpty)
                const _EmptyHomeState()
              else
                ...recentLogs.map(
                  (log) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: NoiseLogCard(
                      log: log,
                      onTap: () => onSelectLog(log),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.accentSoft,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final Color accentSoft;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accentSoft,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: QuietraColors.ink,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: QuietraColors.inkMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHomeState extends StatelessWidget {
  const _EmptyHomeState();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: QuietraColors.primarySoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: QuietraColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'All calm for now',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: QuietraColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'When you notice recurring or disruptive noise, log it objectively with context.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: QuietraColors.inkMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
