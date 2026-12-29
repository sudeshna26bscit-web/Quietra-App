import 'package:flutter/material.dart';
import '../models/noise_log.dart';
import '../services/auth_service.dart';

class NoiseLogStore extends ChangeNotifier {
  NoiseLogStore({bool seedData = true}) {
    if (seedData) {
      _logs.addAll(_buildSampleLogs());
    }
  }

  final List<NoiseLog> _logs = [];
  QuietHoursConfig _quietHours = const QuietHoursConfig(
    start: TimeOfDay(hour: 22, minute: 0),
    end: TimeOfDay(hour: 7, minute: 0),
  );
  final SecureAuthService authService = SecureAuthService();
  bool _privacyModeDefault = true;
  bool _hasCompletedOnboarding = false;
  bool _isAuthenticated = false;
  bool _showRegisterScreen = false;
  String? _userFullName;
  String? _userEmail;
  String? _userPhone;

  List<NoiseLog> get logs => List.unmodifiable(_logs);
  QuietHoursConfig get quietHours => _quietHours;
  bool get privacyModeDefault => _privacyModeDefault;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isAuthenticated => _isAuthenticated;
  bool get showRegisterScreen => _showRegisterScreen;
  String? get userFullName => _userFullName;
  String? get userEmail => _userEmail;
  String? get userPhone => _userPhone;

  bool get isCurrentlyQuietHours => _quietHours.isWithinQuietHours(DateTime.now());

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    _showRegisterScreen = false;
    notifyListeners();
  }

  void reopenOnboarding() {
    _hasCompletedOnboarding = false;
    notifyListeners();
  }

  void openRegisterScreen() {
    _showRegisterScreen = true;
    notifyListeners();
  }

  void openLoginScreen() {
    _showRegisterScreen = false;
    notifyListeners();
  }

  void signInResident({
    required String fullName,
    required String email,
    required String phone,
  }) {
    _userFullName = fullName;
    _userEmail = email;
    _userPhone = phone;
    _isAuthenticated = true;
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    _showRegisterScreen = false;
    notifyListeners();
  }

  void updateQuietHours(QuietHoursConfig config) {
    _quietHours = config;
    for (var i = 0; i < _logs.length; i++) {
      final log = _logs[i];
      _logs[i] = log.copyWith(isQuietHours: config.isWithinQuietHours(log.timestamp));
    }
    notifyListeners();
  }

  void setPrivacyModeDefault(bool value) {
    _privacyModeDefault = value;
    notifyListeners();
  }

  void addLog({
    required NoiseCategory category,
    required int intensity,
    required int durationMinutes,
    required DateTime timestamp,
    required String location,
    required FairnessContext context,
    String notes = '',
    bool? hideExactUnit,
    List<EvidenceAttachment> evidence = const [],
  }) {
    final cleanLocation = location.trim().isEmpty ? 'General neighbourhood' : location.trim();
    final newLog = NoiseLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      category: category,
      intensity: intensity,
      durationMinutes: durationMinutes,
      timestamp: timestamp,
      location: cleanLocation,
      context: context,
      status: LogStatus.logged,
      isQuietHours: _quietHours.isWithinQuietHours(timestamp),
      notes: notes.trim(),
      hideExactUnit: hideExactUnit ?? _privacyModeDefault,
      evidence: List.unmodifiable(evidence),
    );
    _logs.insert(0, newLog);
    _logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    notifyListeners();
  }

  void updateStatus(String id, LogStatus status, {String? resolutionNote}) {
    final index = _logs.indexWhere((log) => log.id == id);
    if (index == -1) return;
    _logs[index] = _logs[index].copyWith(
      status: status,
      resolutionNote: resolutionNote ?? _logs[index].resolutionNote,
    );
    notifyListeners();
  }

  void deleteLog(String id) {
    _logs.removeWhere((log) => log.id == id);
    notifyListeners();
  }

  void clearAllLogs() {
    _logs.clear();
    notifyListeners();
  }

  void restoreSampleLogs() {
    _logs
      ..clear()
      ..addAll(_buildSampleLogs());
    notifyListeners();
  }

  NoiseLog? findById(String id) {
    for (final log in _logs) {
      if (log.id == id) return log;
    }
    return null;
  }

  // Computed metrics
  int get totalLogs => _logs.length;

  int get quietHoursLogsCount => _logs.where((l) => l.isQuietHours).length;

  int get resolvedCount => _logs.where((l) => l.status == LogStatus.resolved).length;

  int get activeOpenCount =>
      _logs.where((l) => l.status == LogStatus.logged || l.status == LogStatus.shared).length;

  double get averageIntensity {
    if (_logs.isEmpty) return 0;
    final total = _logs.fold<int>(0, (sum, l) => sum + l.intensity);
    return total / _logs.length;
  }

  int get averageEstimatedDb {
    if (_logs.isEmpty) return 0;
    final total = _logs.fold<int>(0, (sum, l) => sum + l.estimatedDb);
    return (total / _logs.length).round();
  }

  Map<NoiseCategory, int> get categoryCounts {
    final map = <NoiseCategory, int>{
      for (final c in NoiseCategory.values) c: 0,
    };
    for (final log in _logs) {
      map[log.category] = (map[log.category] ?? 0) + 1;
    }
    return map;
  }

  List<DailyLogBucket> get lastSevenDaysBuckets {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final buckets = <DailyLogBucket>[];
    for (var i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final dayLogs = _logs.where((l) =>
          l.timestamp.year == day.year &&
          l.timestamp.month == day.month &&
          l.timestamp.day == day.day);
      final quiet = dayLogs.where((l) => l.isQuietHours).length;
      final daytime = dayLogs.where((l) => !l.isQuietHours).length;
      buckets.add(DailyLogBucket(
        day: day,
        label: Formatters.weekdayShort(day),
        daytimeCount: daytime,
        quietHoursCount: quiet,
      ));
    }
    return buckets;
  }

  String get peakWindowInsight {
    if (_logs.isEmpty) {
      return 'Add your first log to discover patterns across your neighbourhood.';
    }
    final quietRatio = quietHoursLogsCount / _logs.length;
    if (quietRatio >= 0.5) {
      return 'Most recent entries (${(quietRatio * 100).round()}%) occurred during quiet hours (${_quietHours.formatWindow()}).';
    }
    final topEntry = categoryCounts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return '${topEntry.key.label} accounts for the largest share of logs (${topEntry.value} of ${_logs.length}).';
  }

  String buildFairSummaryReport() {
    final buffer = StringBuffer()
      ..writeln('Quietra — Neutral Neighbourhood Noise Summary')
      ..writeln('Quiet Hours Window: ${_quietHours.formatWindow()}')
      ..writeln('Total Entries: $totalLogs  |  Quiet Hours: $quietHoursLogsCount  |  Resolved: $resolvedCount')
      ..writeln('Average Perceived Level: ~${averageEstimatedDb > 0 ? "$averageEstimatedDb dB" : "N/A"}')
      ..writeln('---');

    for (final log in _logs.take(15)) {
      buffer.writeln(
        '• ${Formatters.fullDateTime(log.timestamp)} | ${log.category.label} | '
        '${log.intensityLabel} (~${log.estimatedDb} dB), ${log.durationLabel} | '
        '${log.location} | ${log.status.label}',
      );
      if (log.notes.isNotEmpty) {
        buffer.writeln('  Note: ${log.notes}');
      }
    }
    return buffer.toString().trim();
  }

  List<NoiseLog> _buildSampleLogs() {
    final now = DateTime.now();
    return [
      NoiseLog(
        id: 'sample-1',
        category: NoiseCategory.music,
        intensity: 7,
        durationMinutes: 45,
        timestamp: DateTime(now.year, now.month, now.day, 22, 40).subtract(const Duration(days: 1)),
        location: 'Near Maple St & 4th Ave',
        context: FairnessContext.oneOff,
        status: LogStatus.acknowledged,
        isQuietHours: true,
        notes: 'Steady bass audible indoors with windows closed. Appeared to be a small weekend get-together.',
        resolutionNote: 'Friendly note left; neighbour acknowledged and lowered volume around 11:25 PM.',
      ),
      NoiseLog(
        id: 'sample-2',
        category: NoiseCategory.construction,
        intensity: 6,
        durationMinutes: 120,
        timestamp: DateTime(now.year, now.month, now.day, 9, 15).subtract(const Duration(days: 1)),
        location: 'North Courtyard Block',
        context: FairnessContext.unavoidable,
        status: LogStatus.logged,
        isQuietHours: false,
        notes: 'Drilling and tile saw during permitted daytime maintenance hours.',
      ),
      NoiseLog(
        id: 'sample-3',
        category: NoiseCategory.pets,
        intensity: 5,
        durationMinutes: 20,
        timestamp: DateTime(now.year, now.month, now.day, 23, 10).subtract(const Duration(days: 2)),
        location: 'East Walkway',
        context: FairnessContext.recurring,
        status: LogStatus.shared,
        isQuietHours: true,
        notes: 'Repeated barking near the patio gate late at night; calmed down once owner returned.',
      ),
      NoiseLog(
        id: 'sample-4',
        category: NoiseCategory.gathering,
        intensity: 8,
        durationMinutes: 90,
        timestamp: DateTime(now.year, now.month, now.day, 23, 30).subtract(const Duration(days: 3)),
        location: 'Rooftop Terrace Area',
        context: FairnessContext.discussed,
        status: LogStatus.resolved,
        isQuietHours: true,
        notes: 'Loud conversation and laughter echoing across the inner lane.',
        resolutionNote: 'Community coordinator shared quiet hours reminder. No issues since.',
      ),
      NoiseLog(
        id: 'sample-5',
        category: NoiseCategory.traffic,
        intensity: 4,
        durationMinutes: 15,
        timestamp: DateTime(now.year, now.month, now.day, 6, 20).subtract(const Duration(days: 4)),
        location: 'West Gate Lane',
        context: FairnessContext.unavoidable,
        status: LogStatus.resolved,
        isQuietHours: true,
        notes: 'Early delivery truck idling while unloading parcels.',
        resolutionNote: 'Vendor asked to switch off engine while unloading.',
      ),
      NoiseLog(
        id: 'sample-6',
        category: NoiseCategory.appliances,
        intensity: 3,
        durationMinutes: 30,
        timestamp: DateTime(now.year, now.month, now.day, 18, 5).subtract(const Duration(days: 5)),
        location: 'Building B Shared Wall',
        context: FairnessContext.oneOff,
        status: LogStatus.resolved,
        isQuietHours: false,
        notes: 'Vacuuming and furniture movement during early evening.',
      ),
    ];
  }
}

class DailyLogBucket {
  const DailyLogBucket({
    required this.day,
    required this.label,
    required this.daytimeCount,
    required this.quietHoursCount,
  });

  final DateTime day;
  final String label;
  final int daytimeCount;
  final int quietHoursCount;

  int get total => daytimeCount + quietHoursCount;
}
