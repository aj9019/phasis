import 'package:flutter/material.dart';

class PeriodRecord {
  final String id;
  final DateTime start;
  final DateTime? end;

  const PeriodRecord({
    required this.id,
    required this.start,
    this.end,
  });

  bool contains(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = DateTime(start.year, start.month, start.day);
    final e = end != null ? DateTime(end!.year, end!.month, end!.day) : s;
    return !d.isBefore(s) && !d.isAfter(e);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'start_date': formatIso(start),
        'end_date': end != null ? formatIso(end!) : null,
      };
}

class DailyLog {
  final String? flow; // light, medium, heavy
  final String? mood;
  final List<String> symptoms;
  final String note;

  const DailyLog({
    this.flow,
    this.mood,
    this.symptoms = const [],
    this.note = '',
  });

  bool get isEmpty =>
      (flow == null || flow!.isEmpty) &&
      (mood == null || mood!.isEmpty) &&
      symptoms.isEmpty &&
      note.trim().isEmpty;

  DailyLog copyWith({
    String? flow,
    bool clearFlow = false,
    String? mood,
    bool clearMood = false,
    List<String>? symptoms,
    String? note,
  }) {
    return DailyLog(
      flow: clearFlow ? null : (flow ?? this.flow),
      mood: clearMood ? null : (mood ?? this.mood),
      symptoms: symptoms ?? this.symptoms,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'flow': flow,
        'mood': mood,
        'symptoms': symptoms,
        'note': note,
      };
}

class ConsentRecord {
  final String policyVersion;
  final bool acceptedPrivacyConsent;
  final bool acceptedTerms;
  final DateTime acceptedAt;

  const ConsentRecord({
    required this.policyVersion,
    required this.acceptedPrivacyConsent,
    required this.acceptedTerms,
    required this.acceptedAt,
  });

  bool get isValid => acceptedPrivacyConsent && acceptedTerms;
}

class CyclePrediction {
  final bool hasPeriod;
  final bool hasEstimate;
  final PeriodRecord? lastPeriod;
  final int? cycleDay;
  final int? medianLength;
  final int? uncertaintyDays;
  final DateTime? estimatedStart;
  final DateTime? estimatedEnd;

  const CyclePrediction({
    required this.hasPeriod,
    required this.hasEstimate,
    this.lastPeriod,
    this.cycleDay,
    this.medianLength,
    this.uncertaintyDays,
    this.estimatedStart,
    this.estimatedEnd,
  });

  bool isEstimatedDate(DateTime date) {
    if (!hasEstimate || estimatedStart == null) {
      return false;
    }
    final d = DateTime(date.year, date.month, date.day);
    final start0 = DateTime(
      estimatedStart!.year,
      estimatedStart!.month,
      estimatedStart!.day,
    );
    if (d.isBefore(start0)) return false;

    final len = (medianLength ?? 28).clamp(20, 45);
    final periodDays = (lastPeriod != null && lastPeriod!.end != null)
        ? (lastPeriod!.end!.difference(lastPeriod!.start).inDays + 1)
            .clamp(3, 8)
        : 5;

    final daysSinceFirst = d.difference(start0).inDays;
    final cycleIndex = daysSinceFirst ~/ len;
    // Project up to 14 future cycles (~12+ months ahead)
    if (cycleIndex >= 14) return false;
    final dayInCycle = daysSinceFirst % len;
    return dayInCycle < periodDays;
  }
}

class MoodOption {
  final String id;
  final String label;
  final IconData icon;
  const MoodOption(this.id, this.label, this.icon);
}

const kMoodOptions = <MoodOption>[
  MoodOption('happy', 'Happy', Icons.wb_sunny_outlined),
  MoodOption('calm', 'Calm', Icons.spa_outlined),
  MoodOption('sad', 'Sad', Icons.cloud_outlined),
  MoodOption('irritated', 'Irritated', Icons.bolt_outlined),
  MoodOption('anxious', 'Anxious', Icons.waves_outlined),
  MoodOption('tired', 'Tired', Icons.bedtime_outlined),
];

class SymptomOption {
  final String id;
  final String label;
  final IconData icon;
  const SymptomOption(this.id, this.label, this.icon);
}

const kSymptomOptionsList = <SymptomOption>[
  SymptomOption('cramps', 'Cramps', Icons.healing_outlined),
  SymptomOption('headache', 'Headache', Icons.psychology_outlined),
  SymptomOption('bloating', 'Bloating', Icons.bubble_chart_outlined),
  SymptomOption('fatigue', 'Fatigue', Icons.battery_2_bar_rounded),
  SymptomOption('acne', 'Acne', Icons.auto_awesome_outlined),
  SymptomOption('back_pain', 'Back pain', Icons.accessibility_new_rounded),
];

const kSymptomOptions = <String, String>{
  'cramps': 'Cramps',
  'headache': 'Headache',
  'bloating': 'Bloating',
  'fatigue': 'Fatigue',
  'acne': 'Acne',
  'back_pain': 'Back pain',
};

String formatIso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String formatReadable(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}
