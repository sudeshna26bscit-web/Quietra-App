import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/noise_log_store.dart';
import '../theme/quietra_theme.dart';
import '../widgets/weekly_chart.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.store,
  });

  final NoiseLogStore store;

  Future<void> _copyReport(BuildContext context) async {
    final report = store.buildFairSummaryReport();
    await Clipboard.setData(ClipboardData(text: report));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fair summary copied to clipboard.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final counts = store.categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = store.totalLogs == 0 ? 1 : store.totalLogs;

    return Scaffold(
      backgroundColor: QuietraColors.background,
      appBar: AppBar(
        title: const Text('Fairness Insights'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          // Insight highlight card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: QuietraColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: QuietraColors.primary.withAlpha(51)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: QuietraColors.primaryDark,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pattern Overview',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: QuietraColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        store.peakWindowInsight,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: QuietraColors.ink,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Weekly chart card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Last 7 Days Activity',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: QuietraColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Quiet hours vs. daytime entries',
                    style: TextStyle(
                      fontSize: 13,
                      color: QuietraColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  WeeklyActivityChart(buckets: store.lastSevenDaysBuckets),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Category Breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'By Noise Source',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: QuietraColors.ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...counts.map((entry) {
                    final ratio = entry.value / total;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                entry.key.icon,
                                size: 18,
                                color: entry.key.accentColor,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.key.label,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: QuietraColors.ink,
                                  ),
                                ),
                              ),
                              Text(
                                '${entry.value}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: QuietraColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                              backgroundColor: QuietraColors.surfaceMuted,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                entry.key.accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Export neutral summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Share a Balanced Summary',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: QuietraColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Copy a neutral, timestamped report suitable for a neighbour conversation, HOA, or building manager.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: QuietraColors.inkMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: store.totalLogs == 0
                          ? null
                          : () => _copyReport(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: QuietraColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text(
                        'Copy Fair Summary Report',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
