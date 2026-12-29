import 'package:flutter/material.dart';
import '../models/noise_log.dart';
import '../state/noise_log_store.dart';
import '../theme/quietra_theme.dart';

class LogNoiseScreen extends StatefulWidget {
  const LogNoiseScreen({
    super.key,
    required this.store,
  });

  final NoiseLogStore store;

  @override
  State<LogNoiseScreen> createState() => _LogNoiseScreenState();
}

class _LogNoiseScreenState extends State<LogNoiseScreen> {
  final _formKey = GlobalKey<FormState>();

  NoiseCategory _category = NoiseCategory.music;
  int _intensity = 5;
  int _durationMinutes = 15;
  DateTime _timestamp = DateTime.now();
  FairnessContext _context = FairnessContext.oneOff;
  late bool _hideExactUnit;
  final List<EvidenceAttachment> _evidence = [];

  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  static const List<int> _durationOptions = [5, 15, 30, 60, 120];

  @override
  void initState() {
    super.initState();
    _hideExactUnit = widget.store.privacyModeDefault;
  }

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _durationChipLabel(int mins) {
    if (mins < 60) return '$mins min';
    if (mins == 60) return '1 hr';
    return '2+ hrs';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _timestamp,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _timestamp = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _timestamp.hour,
        _timestamp.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _timestamp.hour, minute: _timestamp.minute),
    );
    if (picked == null) return;
    setState(() {
      _timestamp = DateTime(
        _timestamp.year,
        _timestamp.month,
        _timestamp.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  void _addEvidence(EvidenceType type) {
    final index = _evidence.length + 1;
    final stamp = '${_timestamp.hour.toString().padLeft(2, '0')}${_timestamp.minute.toString().padLeft(2, '0')}';
    final (fileName, sizeLabel) = switch (type) {
      EvidenceType.photo => ('noise_photo_${stamp}_$index.jpg', '1.4 MB'),
      EvidenceType.audio => ('sound_clip_${stamp}_$index.m4a', '640 KB'),
      EvidenceType.document => ('note_summary_${stamp}_$index.pdf', '180 KB'),
    };

    setState(() {
      _evidence.add(
        EvidenceAttachment(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          fileName: fileName,
          type: type,
          sizeLabel: sizeLabel,
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Attached $fileName (local preview).'),
      ),
    );
  }

  void _removeEvidence(String id) {
    setState(() => _evidence.removeWhere((item) => item.id == id));
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    widget.store.addLog(
      category: _category,
      intensity: _intensity,
      durationMinutes: _durationMinutes,
      timestamp: _timestamp,
      location: _locationController.text,
      context: _context,
      notes: _descriptionController.text,
      hideExactUnit: _hideExactUnit,
      evidence: _evidence,
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Noise complaint submitted fairly.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isQuiet = widget.store.quietHours.isWithinQuietHours(_timestamp);
    final approxDb = 35 + (_intensity * 6);
    final levelLabel = _intensity <= 3
        ? 'Soft'
        : _intensity <= 6
            ? 'Moderate'
            : _intensity <= 8
                ? 'Loud'
                : 'Very Loud';
    final levelColor = _intensity <= 3
        ? QuietraColors.calm
        : _intensity <= 6
            ? QuietraColors.amber
            : QuietraColors.coral;

    return Scaffold(
      backgroundColor: QuietraColors.background,
      appBar: AppBar(
        title: const Text('Submit Noise Report'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            if (isQuiet)
              Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: QuietraColors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.nightlight_round,
                      color: QuietraColors.primaryDark,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This time falls within Quiet Hours and will be tagged automatically.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: QuietraColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const _SectionLabel('Noise Category'),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.15,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: NoiseCategory.values.map((cat) {
                final selected = cat == _category;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _category = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: selected
                          ? QuietraColors.primarySoft
                          : QuietraColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? QuietraColors.primary
                            : QuietraColors.border,
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          cat.icon,
                          color: selected
                              ? QuietraColors.primaryDark
                              : cat.accentColor,
                          size: 24,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cat.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w600,
                            color: selected
                                ? QuietraColors.primaryDark
                                : QuietraColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),

            const _SectionLabel('Date & Time'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: QuietraColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: QuietraColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.calendar_today_rounded, size: 17),
                    label: Text(Formatters.shortDate(_timestamp)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: QuietraColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: QuietraColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.access_time_rounded, size: 17),
                    label: Text(Formatters.timeFromDate(_timestamp)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            const _SectionLabel('Location'),
            const SizedBox(height: 10),
            TextFormField(
              controller: _locationController,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if ((value?.trim() ?? '').isEmpty) {
                  return 'Please enter the general area or street.';
                }
                return null;
              },
              decoration: const InputDecoration(
                hintText: 'e.g. Near Maple St & 4th Ave',
                prefixIcon: Icon(
                  Icons.location_on_outlined,
                  color: QuietraColors.inkSubtle,
                ),
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Keep exact unit private',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
              ),
              value: _hideExactUnit,
              onChanged: (value) =>
                  setState(() => _hideExactUnit = value ?? true),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 10),

            const _SectionLabel('Perceived Loudness'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          levelLabel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: levelColor,
                          ),
                        ),
                        Text(
                          '$_intensity / 10 (~$approxDb dB)',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: QuietraColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _intensity.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      activeColor: levelColor,
                      onChanged: (value) =>
                          setState(() => _intensity = value.round()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            const _SectionLabel('Duration'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _durationOptions.map((mins) {
                return ChoiceChip(
                  label: Text(_durationChipLabel(mins)),
                  selected: _durationMinutes == mins,
                  onSelected: (_) => setState(() => _durationMinutes = mins),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),

            const _SectionLabel('Fairness Context'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: FairnessContext.values.map((ctx) {
                return ChoiceChip(
                  label: Text(ctx.label),
                  selected: _context == ctx,
                  onSelected: (_) => setState(() => _context = ctx),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),

            const _SectionLabel('Description'),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Please add a short factual description.';
                }
                if (trimmed.length < 10) {
                  return 'Add a bit more detail (at least 10 characters).';
                }
                return null;
              },
              decoration: const InputDecoration(
                hintText:
                    'Describe what you heard factually without blame (e.g. steady bass audible indoors)...',
              ),
            ),
            const SizedBox(height: 22),

            // Optional Evidence Upload
            const Row(
              children: [
                _SectionLabel('Evidence Upload'),
                SizedBox(width: 8),
                Text(
                  '(Optional)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: QuietraColors.inkSubtle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Attach a photo, short audio clip, or document to support your report fairly.',
              style: TextStyle(
                fontSize: 12.5,
                color: QuietraColors.inkMuted,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: QuietraColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: QuietraColors.border,
                  width: 1.2,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _EvidenceButton(
                          icon: EvidenceType.photo.icon,
                          label: 'Photo',
                          onTap: () => _addEvidence(EvidenceType.photo),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _EvidenceButton(
                          icon: EvidenceType.audio.icon,
                          label: 'Audio',
                          onTap: () => _addEvidence(EvidenceType.audio),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _EvidenceButton(
                          icon: EvidenceType.document.icon,
                          label: 'File',
                          onTap: () => _addEvidence(EvidenceType.document),
                        ),
                      ),
                    ],
                  ),
                  if (_evidence.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    ..._evidence.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: QuietraColors.primarySoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                item.type.icon,
                                size: 18,
                                color: QuietraColors.primaryDark,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.fileName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: QuietraColors.ink,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${item.type.label} · ${item.sizeLabel}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: QuietraColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove attachment',
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: QuietraColors.inkMuted,
                              ),
                              onPressed: () => _removeEvidence(item.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: QuietraColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Submit Noise Report',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EvidenceButton extends StatelessWidget {
  const _EvidenceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: QuietraColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: QuietraColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: QuietraColors.primaryDark),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: QuietraColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: QuietraColors.ink,
      ),
    );
  }
}
