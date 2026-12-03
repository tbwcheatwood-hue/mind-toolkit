import 'dart:math' as math;
import '../../../core/database/app_database.dart';

enum InsightsRange {
  days7(7, '7D'),
  days30(30, '30D'),
  days90(90, '90D');

  const InsightsRange(this.days, this.label);

  final int days;
  final String label;
}

class SudsPoint {
  const SudsPoint({
    required this.timestamp,
    required this.before,
    required this.after,
    required this.label,
  });

  final DateTime timestamp;
  final int before;
  final int after;
  final String label;

  int get drop => before - after;
}

class SkillEffectiveness {
  const SkillEffectiveness({
    required this.skillTitle,
    required this.sessions,
    required this.averageDrop,
  });

  final String skillTitle;
  final int sessions;
  final double averageDrop;
}

class DistortionCount {
  const DistortionCount({
    required this.name,
    required this.count,
  });

  final String name;
  final int count;
}

class SleepEmotionPoint {
  const SleepEmotionPoint({
    required this.cardDate,
    required this.sleepHours,
    required this.avgDistress,
    required this.joy,
  });

  final String cardDate;
  final double sleepHours;
  final double avgDistress;
  final int joy;
}

class InsightsSnapshot {
  const InsightsSnapshot({
    required this.sudsTrend,
    required this.skillEffectiveness,
    required this.distortionFrequencies,
    required this.sleepEmotionPoints,
    required this.sleepDistressCorrelation,
    required this.totalSessions,
    required this.averageSudsDrop,
    required this.loggedDiaryDays,
  });

  final List<SudsPoint> sudsTrend;
  final List<SkillEffectiveness> skillEffectiveness;
  final List<DistortionCount> distortionFrequencies;
  final List<SleepEmotionPoint> sleepEmotionPoints;
  final double? sleepDistressCorrelation;
  final int totalSessions;
  final double? averageSudsDrop;
  final int loggedDiaryDays;
}

double? _pearsonCorrelation(List<double> xs, List<double> ys) {
  if (xs.length < 3 || xs.length != ys.length) return null;
  final n = xs.length;
  final meanX = xs.reduce((a, b) => a + b) / n;
  final meanY = ys.reduce((a, b) => a + b) / n;

  var num = 0.0;
  var denX = 0.0;
  var denY = 0.0;
  for (var i = 0; i < n; i++) {
    final dx = xs[i] - meanX;
    final dy = ys[i] - meanY;
    num += dx * dy;
    denX += dx * dx;
    denY += dy * dy;
  }

  final denom = math.sqrt(denX * denY);
  if (denom == 0) return null;
  return (num / denom).clamp(-1.0, 1.0);
}

InsightsSnapshot computeInsightsSnapshot({
  required int days,
  required List<ThoughtRecord> thoughtRecords,
  required List<SkillSessionLog> skillLogs,
  required List<DiaryCard> diaryCards,
  DateTime? now,
}) {
  final referenceNow = now ?? DateTime.now();
  final cutoff = referenceNow.subtract(Duration(days: days));
  final cutoffDateStr =
      '${cutoff.year.toString().padLeft(4, '0')}-${cutoff.month.toString().padLeft(2, '0')}-${cutoff.day.toString().padLeft(2, '0')}';

  final filteredThoughts =
      thoughtRecords.where((t) => !t.createdAt.isBefore(cutoff)).toList();
  final filteredLogs =
      skillLogs.where((l) => !l.completedAt.isBefore(cutoff)).toList();
  final filteredCards = diaryCards
      .where((c) => c.cardDate.compareTo(cutoffDateStr) >= 0)
      .toList();

  final sudsPoints = <SudsPoint>[];
  final dropsBySkill = <String, List<int>>{};

  for (final t in filteredThoughts) {
    final before = t.sudsBefore ??
        (t.intensityBefore != null ? (t.intensityBefore! / 10).round() : null);
    final after = t.sudsAfter ??
        (t.intensityAfter != null ? (t.intensityAfter! / 10).round() : null);
    if (before != null && after != null) {
      sudsPoints.add(
        SudsPoint(
          timestamp: t.createdAt,
          before: before,
          after: after,
          label: 'Thought Reframe',
        ),
      );
      dropsBySkill.putIfAbsent('Thought Reframe', () => []).add(before - after);
    }
  }

  for (final l in filteredLogs) {
    if (l.sudsBefore != null && l.sudsAfter != null) {
      sudsPoints.add(
        SudsPoint(
          timestamp: l.completedAt,
          before: l.sudsBefore!,
          after: l.sudsAfter!,
          label: l.skillTitle,
        ),
      );
      dropsBySkill
          .putIfAbsent(l.skillTitle, () => [])
          .add(l.sudsBefore! - l.sudsAfter!);
    }
  }

  sudsPoints.sort((a, b) => a.timestamp.compareTo(b.timestamp));

  final effectiveness = dropsBySkill.entries.map((entry) {
    final avg =
        entry.value.reduce((a, b) => a + b) / entry.value.length.toDouble();
    return SkillEffectiveness(
      skillTitle: entry.key,
      sessions: entry.value.length,
      averageDrop: avg,
    );
  }).toList()
    ..sort((a, b) {
      final cmp = b.averageDrop.compareTo(a.averageDrop);
      if (cmp != 0) return cmp;
      return b.sessions.compareTo(a.sessions);
    });

  final distortionCounts = <String, int>{};
  for (final t in filteredThoughts) {
    for (final d in t.distortions) {
      distortionCounts[d] = (distortionCounts[d] ?? 0) + 1;
    }
  }
  final sortedDistortions = distortionCounts.entries
      .map((e) => DistortionCount(name: e.key, count: e.value))
      .toList()
    ..sort((a, b) {
      final cmp = b.count.compareTo(a.count);
      if (cmp != 0) return cmp;
      return a.name.compareTo(b.name);
    });

  final sleepPoints = filteredCards.map((c) {
    final avgDistress = (c.anxiety + c.anger + c.sadness + c.shame) / 4.0;
    return SleepEmotionPoint(
      cardDate: c.cardDate,
      sleepHours: c.sleepHours,
      avgDistress: avgDistress,
      joy: c.joy,
    );
  }).toList();

  final corr = _pearsonCorrelation(
    sleepPoints.map((p) => p.sleepHours).toList(),
    sleepPoints.map((p) => p.avgDistress).toList(),
  );

  final avgDrop = sudsPoints.isEmpty
      ? null
      : sudsPoints.map((p) => p.drop).reduce((a, b) => a + b) /
          sudsPoints.length.toDouble();

  return InsightsSnapshot(
    sudsTrend: sudsPoints,
    skillEffectiveness: effectiveness,
    distortionFrequencies: sortedDistortions,
    sleepEmotionPoints: sleepPoints,
    sleepDistressCorrelation: corr,
    totalSessions: filteredLogs.length + filteredThoughts.length,
    averageSudsDrop: avgDrop,
    loggedDiaryDays: filteredCards.length,
  );
}
