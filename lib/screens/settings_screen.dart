import 'package:flutter/material.dart';
import '../models/noise_log.dart';
import '../state/noise_log_store.dart';
import '../theme/quietra_theme.dart';
import '../widgets/quietra_logo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.store,
  });

  final NoiseLogStore store;

  Future<void> _pickTime(BuildContext context, {required bool isStart}) async {
    final initial = isStart ? store.quietHours.start : store.quietHours.end;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final updated = isStart
        ? store.quietHours.copyWith(start: picked)
        : store.quietHours.copyWith(end: picked);
    store.updateQuietHours(updated);
  }

  void _showGuidelines(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: QuietraColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Community Fairness Guidelines',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: QuietraColors.ink,
              ),
            ),
            SizedBox(height: 14),
            _GuidelineRow(
              number: '1',
              text: 'Stick to observable facts: what you heard, when it started, and how long it lasted.',
            ),
            SizedBox(height: 10),
            _GuidelineRow(
              number: '2',
              text: 'Include fair context. One-off celebrations or permitted daytime work are different from repeated late-night noise.',
            ),
            SizedBox(height: 10),
            _GuidelineRow(
              number: '3',
              text: 'Prefer a friendly check-in before escalating to building management or local authorities.',
            ),
            SizedBox(height: 10),
            _GuidelineRow(
              number: '4',
              text: 'Protect privacy by describing general areas rather than publishing apartment or personal details.',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all logs?'),
        content: const Text(
          'This removes every entry currently stored in Quietra. You can restore sample entries afterward.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: QuietraColors.coral),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      store.clearAllLogs();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QuietraColors.background,
      appBar: AppBar(
        title: const Text('Fairness & Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          const Text(
            'QUIET HOURS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: QuietraColors.inkSubtle,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.bedtime_outlined,
                    color: QuietraColors.primaryDark,
                  ),
                  title: const Text(
                    'Start Time',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Text(
                    Formatters.timeOfDay(store.quietHours.start),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: QuietraColors.primary,
                    ),
                  ),
                  onTap: () => _pickTime(context, isStart: true),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.wb_twilight_rounded,
                    color: QuietraColors.amber,
                  ),
                  title: const Text(
                    'End Time',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Text(
                    Formatters.timeOfDay(store.quietHours.end),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: QuietraColors.primary,
                    ),
                  ),
                  onTap: () => _pickTime(context, isStart: false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'PRIVACY & FAIRNESS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: QuietraColors.inkSubtle,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.visibility_off_outlined,
                    color: QuietraColors.slate,
                  ),
                  title: const Text(
                    'Hide exact unit by default',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Encourage general area labels when sharing logs.',
                  ),
                  value: store.privacyModeDefault,
                  onChanged: store.setPrivacyModeDefault,
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.balance_rounded,
                    color: QuietraColors.primary,
                  ),
                  title: const Text(
                    'Community Fairness Guidelines',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showGuidelines(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'DATA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: QuietraColors.inkSubtle,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.restore_rounded,
                    color: QuietraColors.slate,
                  ),
                  title: const Text(
                    'Restore sample logs',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    store.restoreSampleLogs();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sample logs restored.')),
                    );
                  },
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: QuietraColors.coral,
                  ),
                  title: const Text(
                    'Clear all logs',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: QuietraColors.coral,
                    ),
                  ),
                  onTap: () => _confirmClearAll(context),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: QuietraColors.inkMuted,
                  ),
                  title: const Text(
                    'Sign out',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: store.userEmail != null
                      ? Text(store.userEmail!)
                      : null,
                  onTap: store.signOut,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // App badge
          const Center(
            child: Column(
              children: [
                QuietraLogo(size: 46),
                SizedBox(height: 10),
                Text(
                  'Quietra',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: QuietraColors.ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Manage neighbourhood noise log fairly',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: QuietraColors.inkMuted,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: QuietraColors.inkSubtle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuidelineRow extends StatelessWidget {
  const _GuidelineRow({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: QuietraColors.primarySoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: QuietraColors.primaryDark,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: QuietraColors.ink,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
