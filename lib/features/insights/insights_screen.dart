import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'controllers/insights_analytics.dart';
import 'widgets/distortion_frequency_card.dart';
import 'widgets/skill_effectiveness_chart.dart';
import 'widgets/sleep_emotion_correlation_card.dart';
import 'widgets/suds_trend_chart.dart';
import 'widgets/weekly_llm_summary_card.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  InsightsRange _range = InsightsRange.days30;

  @override
  Widget build(BuildContext context) {
    final thoughtsAsync = ref.watch(allThoughtRecordsProvider);
    final skillLogsAsync = ref.watch(allSkillSessionLogsProvider);
    final diaryCardsAsync = ref.watch(allDiaryCardsProvider);
    final diaryEntriesAsync = ref.watch(allDiaryEntriesProvider);

    final thoughts = thoughtsAsync.asData?.value ?? const <ThoughtRecord>[];
    final skillLogs = skillLogsAsync.asData?.value ?? const <SkillSessionLog>[];
    final diaryCards = diaryCardsAsync.asData?.value ?? const <DiaryCard>[];
    final diaryEntries = diaryEntriesAsync.asData?.value ?? const <DiaryEntry>[];

    final snapshot = computeInsightsSnapshot(
      days: _range.days,
      thoughtRecords: thoughts,
      skillLogs: skillLogs,
      diaryCards: diaryCards,
    );

    final avgDropLabel = snapshot.averageSudsDrop == null
        ? '—'
        : snapshot.averageSudsDrop! >= 0
            ? '-${snapshot.averageSudsDrop!.toStringAsFixed(1)}'
            : '+${snapshot.averageSudsDrop!.abs().toStringAsFixed(1)}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                'Insights & Trends',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(width: 8),
            SegmentedButton<InsightsRange>(
              segments: InsightsRange.values
                  .map((r) => ButtonSegment(value: r, label: Text(r.label)))
                  .toList(),
              selected: {_range},
              onSelectionChanged: (s) => setState(() => _range = s.first),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          '100% offline analytics across your SUDS logs, thought reframes, and DBT diary cards.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _MetricPill(
              icon: Icons.check_circle_outline,
              label: 'Sessions',
              value: '${snapshot.totalSessions}',
              color: AppColors.copper,
            ),
            _MetricPill(
              icon: Icons.trending_down,
              label: 'Avg SUDS Change',
              value: avgDropLabel,
              color: AppColors.sage,
            ),
            _MetricPill(
              icon: Icons.calendar_today_outlined,
              label: 'Diary Card Days',
              value: '${snapshot.loggedDiaryDays}',
              color: AppColors.lavender,
            ),
          ],
        ),
        const SizedBox(height: 14),
        WeeklyLlmSummaryCard(
          diaryEntries: diaryEntries,
          diaryCards: diaryCards,
          thoughtRecords: thoughts,
          skillLogs: skillLogs,
        ),
        const SizedBox(height: 12),
        SudsTrendChart(points: snapshot.sudsTrend),
        const SizedBox(height: 12),
        SkillEffectivenessChart(skills: snapshot.skillEffectiveness),
        const SizedBox(height: 12),
        DistortionFrequencyCard(distortions: snapshot.distortionFrequencies),
        const SizedBox(height: 12),
        SleepEmotionCorrelationCard(
          points: snapshot.sleepEmotionPoints,
          correlation: snapshot.sleepDistressCorrelation,
        ),
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
