import 'package:flutter/material.dart';
import '../theme/quietra_theme.dart';

enum NoiseCategory {
  music('Music & Bass', Icons.music_note_rounded, Color(0xFF5C6BC0)),
  construction('Construction', Icons.construction_rounded, Color(0xFFC78A1B)),
  pets('Pets', Icons.pets_rounded, Color(0xFF2F855A)),
  traffic('Traffic & Engines', Icons.directions_car_rounded, Color(0xFF4B6B7A)),
  gathering('Gathering', Icons.groups_rounded, Color(0xFFC16254)),
  appliances('Appliances', Icons.home_repair_service_rounded, Color(0xFF7B6B8D));

  const NoiseCategory(this.label, this.icon, this.accentColor);
  final String label;
  final IconData icon;
  final Color accentColor;
}

enum LogStatus {
  logged('Logged', QuietraColors.slate, QuietraColors.slateSoft),
  shared('Shared', QuietraColors.amber, QuietraColors.amberSoft),
  acknowledged('Acknowledged', QuietraColors.primary, QuietraColors.primarySoft),
  resolved('Resolved', QuietraColors.calm, QuietraColors.calmSoft);

  const LogStatus(this.label, this.color, this.background);
  final String label;
  final Color color;
  final Color background;
}

enum FairnessContext {
  oneOff('One-off event'),
  recurring('Recurring pattern'),
  unavoidable('Work / unavoidable'),
  discussed('Already discussed');

  const FairnessContext(this.label);
  final String label;
}

class QuietHoursConfig {
  const QuietHoursConfig({
    required this.start,
    required this.end,
  });

  final TimeOfDay start;
  final TimeOfDay end;

  QuietHoursConfig copyWith({TimeOfDay? start, TimeOfDay? end}) {
    return QuietHoursConfig(
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  bool isWithinQuietHours(DateTime dateTime) {
    final minutes = dateTime.hour * 60 + dateTime.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;

    if (startMinutes == endMinutes) return false;
    if (startMinutes < endMinutes) {
      return minutes >= startMinutes && minutes < endMinutes;
    }
    // Wraps past midnight (e.g., 22:00 to 07:00)
    return minutes >= startMinutes || minutes < endMinutes;
  }

  String formatWindow() =>
      '${Formatters.timeOfDay(start)} – ${Formatters.timeOfDay(end)}';
}

enum EvidenceType {
  photo('Photo', Icons.photo_outlined),
  audio('Audio Clip', Icons.mic_none_rounded),
  document('Document', Icons.description_outlined);

  const EvidenceType(this.label, this.icon);
  final String label;
  final IconData icon;
}

class EvidenceAttachment {
  const EvidenceAttachment({
    required this.id,
    required this.fileName,
    required this.type,
    required this.sizeLabel,
  });

  final String id;
  final String fileName;
  final EvidenceType type;
  final String sizeLabel;
}

class NoiseLog {
  const NoiseLog({
    required this.id,
    required this.category,
    required this.intensity,
    required this.durationMinutes,
    required this.timestamp,
    required this.location,
    required this.context,
    required this.status,
    required this.isQuietHours,
    this.notes = '',
    this.resolutionNote = '',
    this.hideExactUnit = true,
    this.evidence = const [],
  });

  final String id;
  final NoiseCategory category;
  final int intensity; // 1 (soft) to 10 (very loud)
  final int durationMinutes;
  final DateTime timestamp;
  final String location;
  final FairnessContext context;
  final LogStatus status;
  final bool isQuietHours;
  final String notes;
  final String resolutionNote;
  final bool hideExactUnit;
  final List<EvidenceAttachment> evidence;

  int get estimatedDb => 35 + (intensity * 6);

  String get intensityLabel {
    if (intensity <= 3) return 'Soft';
    if (intensity <= 6) return 'Moderate';
    if (intensity <= 8) return 'Loud';
    return 'Very Loud';
  }

  Color get intensityColor {
    if (intensity <= 3) return QuietraColors.calm;
    if (intensity <= 6) return QuietraColors.amber;
    return QuietraColors.coral;
  }

  Color get intensitySoftColor {
    if (intensity <= 3) return QuietraColors.calmSoft;
    if (intensity <= 6) return QuietraColors.amberSoft;
    return QuietraColors.coralSoft;
  }

  String get durationLabel {
    if (durationMinutes < 60) return '$durationMinutes min';
    final hours = durationMinutes ~/ 60;
    final mins = durationMinutes % 60;
    if (mins == 0) return '$hours hr${hours > 1 ? 's' : ''}';
    return '${hours}h ${mins}m';
  }

  NoiseLog copyWith({
    NoiseCategory? category,
    int? intensity,
    int? durationMinutes,
    DateTime? timestamp,
    String? location,
    FairnessContext? context,
    LogStatus? status,
    bool? isQuietHours,
    String? notes,
    String? resolutionNote,
    bool? hideExactUnit,
    List<EvidenceAttachment>? evidence,
  }) {
    return NoiseLog(
      id: id,
      category: category ?? this.category,
      intensity: intensity ?? this.intensity,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      timestamp: timestamp ?? this.timestamp,
      location: location ?? this.location,
      context: context ?? this.context,
      status: status ?? this.status,
      isQuietHours: isQuietHours ?? this.isQuietHours,
      notes: notes ?? this.notes,
      resolutionNote: resolutionNote ?? this.resolutionNote,
      hideExactUnit: hideExactUnit ?? this.hideExactUnit,
      evidence: evidence ?? this.evidence,
    );
  }
}

class Formatters {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  static String timeOfDay(TimeOfDay time) {
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  static String timeFromDate(DateTime dt) {
    return timeOfDay(TimeOfDay(hour: dt.hour, minute: dt.minute));
  }

  static String shortDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${_months[dt.month - 1]} ${dt.day}';
  }

  static String fullDateTime(DateTime dt) {
    return '${_weekdays[dt.weekday - 1]}, ${_months[dt.month - 1]} ${dt.day} · ${timeFromDate(dt)}';
  }

  static String weekdayShort(DateTime dt) {
    return _weekdays[dt.weekday - 1];
  }
}
