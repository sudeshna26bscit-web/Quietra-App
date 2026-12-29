import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/noise_log.dart';
import '../state/noise_log_store.dart';
import '../theme/quietra_theme.dart';

class LogDetailScreen extends StatefulWidget {
  const LogDetailScreen({
    super.key,
    required this.store,
    required this.logId,
  });

  final NoiseLogStore store;
  final String logId;

  @override
  State<LogDetailScreen> createState() => _LogDetailScreenState();
}

class _LogDetailScreenState extends State<LogDetailScreen> {
  final TextEditingController _resolutionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final log = widget.store.findById(widget.logId);
    if (log != null) {
      _resolutionController.text = log.resolutionNote;
    }
  }

  @override
  void dispose() {
    _resolutionController.dispose();
    super.dispose();
  }

  Future<void> _copyEntry(NoiseLog log) async {
    final text = 'Quietra Log Entry\n'
        'Time: ${Formatters.fullDateTime(log.timestamp)}'
        '${log.isQuietHours ? " (Quiet Hours)" : ""}\n'
        'Source: ${log.category.label}\n'
        'Level: ${log.intensityLabel} (~${log.estimatedDb} dB)\n'
        'Duration: ${log.durationLabel}\n'
        'Area: ${log.location}\n'
        'Context: ${log.context.label}\n'
        'Status: ${log.status.label}'
        '${log.notes.isNotEmpty ? "\nNotes: ${log.notes}" : ""}'
        '${log.resolutionNote.isNotEmpty ? "\nResolution: ${log.resolutionNote}" : ""}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entry summary copied to clipboard.')),
    );
  }

  Future<void> _deleteLog(NoiseLog log) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete log entry?'),
        content: const Text('This entry will be removed from your history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: QuietraColors.coral),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.store.deleteLog(log.id);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final log = widget.store.findById(widget.logId);
        if (log == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Log Details')),
            body: const Center(child: Text('Entry not found.')),
          );
        }

        return Scaffold(
          backgroundColor: QuietraColors.background,
          appBar: AppBar(
            title: const Text('Log Details'),
            actions: [
              IconButton(
                tooltip: 'Copy summary',
                icon: const Icon(Icons.copy_rounded),
                onPressed: () => _copyEntry(log),
              ),
              IconButton(
                tooltip: 'Delete entry',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: QuietraColors.coral,
                ),
                onPressed: () => _deleteLog(log),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: log.category.accentColor.withAlpha(36),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              log.category.icon,
                              color: log.category.accentColor,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  log.category.label,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: QuietraColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  Formatters.fullDateTime(log.timestamp),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: QuietraColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: log.intensity / 10,
                                minHeight: 9,
                                backgroundColor: QuietraColors.surfaceMuted,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  log.intensityColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${log.intensityLabel} (~${log.estimatedDb} dB)',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: log.intensityColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Area',
                        value: log.hideExactUnit
                            ? '${log.location} (exact unit hidden)'
                            : log.location,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.schedule_rounded,
                        label: 'Duration',
                        value: log.durationLabel,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.balance_rounded,
                        label: 'Context',
                        value: log.context.label,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.nightlight_outlined,
                        label: 'Period',
                        value: log.isQuietHours
                            ? 'During Quiet Hours'
                            : 'Daytime Hours',
                      ),
                      if (log.notes.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Objective Notes',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: QuietraColors.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          log.notes,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: QuietraColors.ink,
                            height: 1.45,
                          ),
                        ),
                      ],
                      if (log.evidence.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Attached Evidence',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: QuietraColors.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...log.evidence.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Icon(
                                  item.type.icon,
                                  size: 18,
                                  color: QuietraColors.primaryDark,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${item.fileName} (${item.sizeLabel})',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: QuietraColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resolution Progress',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: QuietraColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Track fair follow-up calmly from initial note to resolution.',
                        style: TextStyle(
                          fontSize: 13,
                          color: QuietraColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: LogStatus.values.map((status) {
                          final selected = log.status == status;
                          return ChoiceChip(
                            label: Text(status.label),
                            selected: selected,
                            selectedColor: status.background,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? status.color
                                  : QuietraColors.inkMuted,
                            ),
                            onSelected: (_) => widget.store.updateStatus(
                              log.id,
                              status,
                              resolutionNote: _resolutionController.text.trim(),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _resolutionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Add a calm follow-up or resolution note...',
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            widget.store.updateStatus(
                              log.id,
                              log.status,
                              resolutionNote: _resolutionController.text.trim(),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Resolution note saved.'),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: QuietraColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Save Resolution Note',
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
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: QuietraColors.inkSubtle),
        const SizedBox(width: 10),
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: QuietraColors.inkMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: QuietraColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
