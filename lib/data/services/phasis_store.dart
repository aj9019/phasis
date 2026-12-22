import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/notifications/notification_service.dart';
import '../models/cycle_models.dart';

/// Offline-first persistent local store for Phasis.
/// Remembers consent, periods, logs, reminders, and app lock across restarts
/// until the user explicitly deletes all data in Settings.
class PhasisStore extends ChangeNotifier {
  static const currentPolicyVersion = '1.0.0';
  static const _storageKey = 'phasis_device_state_v1';

  SharedPreferences? _prefs;
  ConsentRecord? _consent;
  ThemeMode _themeMode = ThemeMode.light;
  bool _periodReminder = false;
  bool _dailyReminder = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _appLock = false;
  String? _appLockPin;
  bool _isLocked = false;
  bool _waterReminder = false;
  bool _showOvulation = false;
  int _waterGoal = 8;
  int? _customCycleLength;
  final Map<String, int> _waterByDate = {};

  final List<PeriodRecord> _periods = [];
  final Map<String, DailyLog> _logs = {};
  DateTime _selectedDate = dateOnly(DateTime.now());

  ConsentRecord? get consent => _consent;
  bool get hasValidConsent =>
      _consent != null &&
      _consent!.isValid &&
      _consent!.policyVersion == currentPolicyVersion;

  ThemeMode get themeMode => _themeMode;
  bool get periodReminder => _periodReminder;
  bool get dailyReminder => _dailyReminder;
  TimeOfDay get reminderTime => _reminderTime;
  bool get appLock => _appLock;
  bool get isLocked => _isLocked && _appLock && _appLockPin != null;
  bool get waterReminder => _waterReminder;
  bool get showOvulation => _showOvulation;
  int get waterGoal => _waterGoal;
  int? get customCycleLength => _customCycleLength;
  int waterFor(DateTime date) => _waterByDate[formatIso(dateOnly(date))] ?? 0;
  List<PeriodRecord> get periods => List.unmodifiable(_periods);
  DateTime get selectedDate => _selectedDate;

  /// Loads persisted state from device storage.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs?.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;

      final c = data['consent'] as Map<String, dynamic>?;
      if (c != null) {
        _consent = ConsentRecord(
          policyVersion: c['policy_version'] as String? ?? '',
          acceptedPrivacyConsent: c['accepted_privacy'] == true,
          acceptedTerms: c['accepted_terms'] == true,
          acceptedAt: DateTime.tryParse(c['accepted_at'] as String? ?? '') ??
              DateTime.now(),
        );
      }

      _periodReminder = data['period_reminder'] == true;
      _dailyReminder = data['daily_reminder'] == true;
      final rt = data['reminder_time'] as String?;
      if (rt != null && rt.contains(':')) {
        final parts = rt.split(':');
        _reminderTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 20,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }

      _appLock = data['app_lock'] == true;
      _appLockPin = data['app_lock_pin'] as String?;
      if (_appLock && _appLockPin != null && _appLockPin!.isNotEmpty) {
        _isLocked = true;
      }

      _waterReminder = data['water_reminder'] == true;
      _showOvulation = data['show_ovulation'] == true;
      _waterGoal = (data['water_goal'] as num?)?.toInt() ?? 8;
      _customCycleLength = (data['custom_cycle_length'] as num?)?.toInt();
      _waterByDate.clear();
      final wMap = data['water_by_date'] as Map<String, dynamic>? ?? {};
      wMap.forEach((k, v) {
        _waterByDate[k] = (v as num?)?.toInt() ?? 0;
      });

      _periods.clear();
      final pList = data['periods'] as List<dynamic>? ?? [];
      for (final item in pList) {
        final map = item as Map<String, dynamic>;
        final start = DateTime.tryParse(map['start_date'] as String? ?? '');
        if (start != null) {
          final endStr = map['end_date'] as String?;
          _periods.add(PeriodRecord(
            id: map['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
            start: dateOnly(start),
            end: endStr != null ? DateTime.tryParse(endStr) : null,
          ));
        }
      }
      _periods.sort((a, b) => a.start.compareTo(b.start));

      _logs.clear();
      final logMap = data['daily_logs'] as Map<String, dynamic>? ?? {};
      logMap.forEach((key, value) {
        final v = value as Map<String, dynamic>;
        final syms = (v['symptoms'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList();
        _logs[key] = DailyLog(
          flow: v['flow'] as String?,
          mood: v['mood'] as String?,
          symptoms: syms,
          note: v['note'] as String? ?? '',
        );
      });
    } catch (_) {
      // Ignore corrupted local payload
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final payload = jsonEncode({
      'consent': _consent == null
          ? null
          : {
              'policy_version': _consent!.policyVersion,
              'accepted_privacy': _consent!.acceptedPrivacyConsent,
              'accepted_terms': _consent!.acceptedTerms,
              'accepted_at': _consent!.acceptedAt.toIso8601String(),
            },
      'period_reminder': _periodReminder,
      'daily_reminder': _dailyReminder,
      'reminder_time': '${_reminderTime.hour}:${_reminderTime.minute}',
      'app_lock': _appLock,
      'app_lock_pin': _appLockPin,
      'water_reminder': _waterReminder,
      'show_ovulation': _showOvulation,
      'water_goal': _waterGoal,
      'custom_cycle_length': _customCycleLength,
      'water_by_date': _waterByDate,
      'periods': _periods.map((p) => p.toJson()).toList(),
      'daily_logs': _logs.map((k, v) => MapEntry(k, v.toJson())),
    });
    await prefs.setString(_storageKey, payload);
  }

  void acceptConsent() {
    _consent = ConsentRecord(
      policyVersion: currentPolicyVersion,
      acceptedPrivacyConsent: true,
      acceptedTerms: true,
      acceptedAt: DateTime.now(),
    );
    _persist();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = dateOnly(date);
    notifyListeners();
  }

  void setPeriodReminder(bool value) {
    _periodReminder = value;
    _persist();
    if (value) {
      NotificationService.instance.requestPermission().then((granted) {
        if (granted) {
          NotificationService.instance.showDiscreetReminder(
            id: 1,
            title: 'Phasis',
            body: 'A gentle reminder from Phasis — cycle reminders are active.',
          );
        }
      });
    }
    notifyListeners();
  }

  void setDailyReminder(bool value) {
    _dailyReminder = value;
    _persist();
    if (value) {
      NotificationService.instance.requestPermission().then((granted) {
        if (granted) {
          NotificationService.instance.showDiscreetReminder(
            id: 2,
            title: 'Phasis',
            body: 'A gentle check-in reminder from Phasis.',
          );
        }
      });
    }
    notifyListeners();
  }

  void setReminderTime(TimeOfDay time) {
    _reminderTime = time;
    _persist();
    notifyListeners();
  }

  void setShowOvulation(bool value) {
    _showOvulation = value;
    _persist();
    notifyListeners();
  }

  void setCustomCycleLength(int days) {
    _customCycleLength = days.clamp(20, 45);
    _persist();
    notifyListeners();
  }

  void setWaterReminder(bool value) {
    _waterReminder = value;
    _persist();
    if (value) {
      NotificationService.instance.requestPermission().then((granted) {
        if (granted) {
          NotificationService.instance.showDiscreetReminder(
            id: 3,
            title: 'Phasis',
            body: 'Sip check — a cool glass goes a long way.',
          );
        }
      });
    }
    notifyListeners();
  }

  void addWaterGlass(DateTime date, int delta) {
    final key = formatIso(dateOnly(date));
    final next = ((_waterByDate[key] ?? 0) + delta).clamp(0, 24);
    _waterByDate[key] = next;
    _persist();
    notifyListeners();
  }

  void setAppLock(bool value, {String? pin}) {
    _appLock = value;
    if (value && pin != null) {
      _appLockPin = pin;
    } else if (!value) {
      _appLockPin = null;
      _isLocked = false;
    }
    _persist();
    notifyListeners();
  }

  void lockApp() {
    if (_appLock && _appLockPin != null) {
      _isLocked = true;
      notifyListeners();
    }
  }

  bool unlockApp(String enteredPin) {
    if (enteredPin == _appLockPin) {
      _isLocked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  String? addPeriod(DateTime start, DateTime? end) {
    final s = dateOnly(start);
    final e = end != null ? dateOnly(end) : null;
    if (e != null && e.isBefore(s)) {
      return 'End date cannot be earlier than start date.';
    }
    _periods.add(PeriodRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      start: s,
      end: e,
    ));
    _periods.sort((a, b) => a.start.compareTo(b.start));
    _persist();
    notifyListeners();
    return null;
  }

  void deletePeriod(String id) {
    _periods.removeWhere((p) => p.id == id);
    _persist();
    notifyListeners();
  }

  bool isRecordedPeriod(DateTime date) {
    return _periods.any((p) => p.contains(date));
  }

  DailyLog logFor(DateTime date) {
    return _logs[formatIso(dateOnly(date))] ?? const DailyLog();
  }

  void saveLog(DateTime date, DailyLog log) {
    final key = formatIso(dateOnly(date));
    if (log.isEmpty) {
      _logs.remove(key);
    } else {
      _logs[key] = log;
    }
    _persist();
    notifyListeners();
  }

  void toggleQuickMood(DateTime date, String moodId) {
    final current = logFor(date);
    final next = current.mood == moodId
        ? current.copyWith(clearMood: true)
        : current.copyWith(mood: moodId);
    saveLog(date, next);
  }

  CyclePrediction computePrediction() {
    if (_periods.isEmpty) {
      return const CyclePrediction(hasPeriod: false, hasEstimate: false);
    }

    final sorted = [..._periods]..sort((a, b) => a.start.compareTo(b.start));
    final intervals = <int>[];
    for (var i = 1; i < sorted.length; i++) {
      final diff = sorted[i].start.difference(sorted[i - 1].start).inDays;
      if (diff >= 15 && diff <= 60) {
        intervals.add(diff);
      }
    }

    final last = sorted.last;
    final today = dateOnly(DateTime.now());
    final cycleDay = today.difference(last.start).inDays + 1;

    if (intervals.isEmpty) {
      final length = _customCycleLength ?? 28;
      final estStart = last.start.add(Duration(days: length));
      final estEnd = estStart.add(const Duration(days: 4));
      return CyclePrediction(
        hasPeriod: true,
        hasEstimate: true,
        lastPeriod: last,
        cycleDay: cycleDay > 0 ? cycleDay : null,
        medianLength: length,
        uncertaintyDays: 3,
        estimatedStart: estStart,
        estimatedEnd: estEnd,
      );
    }

    final recent = intervals.length > 6
        ? intervals.sublist(intervals.length - 6)
        : [...intervals];
    recent.sort();
    final mid = recent.length ~/ 2;
    final median = _customCycleLength ??
        (recent.length.isEven
            ? ((recent[mid - 1] + recent[mid]) / 2).round()
            : recent[mid]);
    final spread = recent.length > 1
        ? ((recent.last - recent.first) / 2).round().clamp(2, 10)
        : 3;

    final estStart = last.start.add(Duration(days: median));
    final estEnd = estStart.add(const Duration(days: 4));

    return CyclePrediction(
      hasPeriod: true,
      hasEstimate: true,
      lastPeriod: last,
      cycleDay: cycleDay > 0 ? cycleDay : null,
      medianLength: median,
      uncertaintyDays: spread,
      estimatedStart: estStart,
      estimatedEnd: estEnd,
    );
  }

  String exportJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Phasis',
      'exported_at': DateTime.now().toIso8601String(),
      'periods': _periods.map((p) => p.toJson()).toList(),
      'daily_logs': _logs.map((k, v) => MapEntry(k, v.toJson())),
    });
  }

  Future<void> deleteAllData() async {
    _periods.clear();
    _logs.clear();
    _periodReminder = false;
    _dailyReminder = false;
    _appLock = false;
    _appLockPin = null;
    _isLocked = false;
    _consent = null;
    await NotificationService.instance.cancelAll();
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    notifyListeners();
  }
}
