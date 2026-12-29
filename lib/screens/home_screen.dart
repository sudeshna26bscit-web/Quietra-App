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

  String get _firstName {
    final name = store.userFullName?.trim() ?? '';
    if (name.isEmpty) return '';
    return name.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final isQuiet = store.isCurrentlyQuietHours;
    final total = store.totalLogs;
    final pending = store.activeOpenCount;
    final resolved = store.resolvedCount;
    final resolutionRatio = total == 0 ? 0.0 : resolved / total;
    final recentLogs = store.logs.take(4).toList();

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
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (_firstName.isNotEmpty) ...[
                Text(
                  'Hello, $_firstName',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: QuietraColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Here is a calm summary of your neighbourhood noise reports.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: QuietraColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 16),
              ],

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
                    const SizedBox(height: 14),
                    Text(
                      store.quietHours.formatWindow(),
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isQuiet
                          ? 'Keep volume gentle. Any report submitted now is tagged for quiet-hours context.'
                          : 'Standard neighbourhood hours. Context tags help distinguish daytime maintenance.',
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
                        'Submit Noise Report',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              const Text(
                'Reports Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: QuietraColors.ink,
                ),
              ),
              const SizedBox(height: 10),

              // Featured Total Noise Reports Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: QuietraColors.slateSoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.assignment_outlined,
                              color: QuietraColors.slate,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Total Noise Reports',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: QuietraColors.inkMuted,
                                  ),
                                ),
                                Text(
                                  '$total',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: QuietraColors.ink,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: QuietraColors.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.graphic_eq_rounded,
                                  size: 14,
                                  color: QuietraColors.primaryDark,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  store.averageEstimatedDb > 0
                                      ? '~${store.averageEstimatedDb} dB'
                                      : 'No data',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: QuietraColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: resolutionRatio,
                          minHeight: 7,
                          backgroundColor: QuietraColors.surfaceMuted,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            QuietraColors.calm,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '${(resolutionRatio * 100).round()}% resolved fairly',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: QuietraColors.calm,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${store.quietHoursLogsCount} during quiet hours',
                            style: const TextStyle(
                              fontSize: 12,
                              color: QuietraColors.inkMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Pending & Resolved cards
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Pending Reports',
                      value: '$pending',
                      subtitle: 'Logged or shared',
                      icon: Icons.hourglass_bottom_rounded,
                      accent: QuietraColors.amber,
                      accentSoft: QuietraColors.amberSoft,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Resolved Reports',
                      value: '$resolved',
                      subtitle: 'Closed fairly',
                      icon: Icons.check_circle_outline_rounded,
                      accent: QuietraColors.calm,
                      accentSoft: QuietraColors.calmSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent Activity Header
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
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.accentSoft,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color accentSoft;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accentSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 21),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: QuietraColors.ink,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: QuietraColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.5,
                color: QuietraColors.inkMuted,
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
              'When you notice recurring or disruptive noise, submit a report objectively with context.',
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
