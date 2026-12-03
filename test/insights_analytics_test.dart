import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/database/app_database.dart';
import 'package:mind_toolkit/core/database/database_provider.dart';
import 'package:mind_toolkit/features/insights/controllers/insights_analytics.dart';
import 'package:mind_toolkit/features/insights/insights_screen.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('computeInsightsSnapshot aggregates SUDS, skills, distortions, sleep & window',
      () {
    final now = DateTime(2026, 12, 3, 12, 0);

    final thoughts = [
      ThoughtRecord(
        id: 1,
        uuid: 't1',
        updatedAt: 1,
        createdAt: now.subtract(const Duration(days: 2)),
        triggerSituation: 'Feedback',
        automaticThought: 'I failed',
        distortions: const ['All-or-Nothing', 'Catastrophizing'],
        balancedAlternative: 'One note is feedback, not failure.',
        sudsBefore: 8,
        sudsAfter: 4,
      ),
      ThoughtRecord(
        id: 2,
        uuid: 't2',
        updatedAt: 2,
        createdAt: now.subtract(const Duration(days: 20)),
        triggerSituation: 'Old trigger',
        automaticThought: 'Old thought',
        distortions: const ['Catastrophizing'],
        balancedAlternative: 'Old reframe',
        sudsBefore: 6,
        sudsAfter: 3,
      ),
    ];

    final skillLogs = [
      SkillSessionLog(
        id: 1,
        uuid: 's1',
        updatedAt: 1,
        completedAt: now.subtract(const Duration(days: 1)),
        skillId: 'sos-tipp',
        skillTitle: 'TIPP Cold Reset',
        source: 'sos',
        sudsBefore: 9,
        sudsAfter: 3,
      ),
      SkillSessionLog(
        id: 2,
        uuid: 's2',
        updatedAt: 2,
        completedAt: now.subtract(const Duration(days: 3)),
        skillId: 'sos-breath',
        skillTitle: 'Box Breathing',
        source: 'sos',
        sudsBefore: 5,
        sudsAfter: 3,
      ),
    ];

    // Perfect negative correlation: more sleep -> lower distress.
    final diaryCards = [
      DiaryCard(
        id: 1,
        uuid: 'c1',
        updatedAt: 1,
        cardDate: '2026-12-01',
        sleepHours: 5.0,
        anxiety: 4,
        anger: 4,
        sadness: 4,
        shame: 4,
        joy: 1,
        urgeWithdraw: 3,
        urgeAvoid: 3,
        urgeRuminate: 3,
        urgeSnap: 2,
        skillsPracticed: const ['TIPP'],
      ),
      DiaryCard(
        id: 2,
        uuid: 'c2',
        updatedAt: 2,
        cardDate: '2026-12-02',
        sleepHours: 7.0,
        anxiety: 2,
        anger: 2,
        sadness: 2,
        shame: 2,
        joy: 3,
        urgeWithdraw: 1,
        urgeAvoid: 1,
        urgeRuminate: 1,
        urgeSnap: 0,
        skillsPracticed: const ['Box Breathing'],
      ),
      DiaryCard(
        id: 3,
        uuid: 'c3',
        updatedAt: 3,
        cardDate: '2026-12-03',
        sleepHours: 9.0,
        anxiety: 0,
        anger: 0,
        sadness: 0,
        shame: 0,
        joy: 5,
        urgeWithdraw: 0,
        urgeAvoid: 0,
        urgeRuminate: 0,
        urgeSnap: 0,
        skillsPracticed: const [],
      ),
    ];

    final snap7 = computeInsightsSnapshot(
      days: 7,
      thoughtRecords: thoughts,
      skillLogs: skillLogs,
      diaryCards: diaryCards,
      now: now,
    );

    expect(snap7.totalSessions, 3);
    expect(snap7.sudsTrend.length, 3);
    expect(snap7.averageSudsDrop, closeTo(4.0, 0.01)); // (4 + 6 + 2) / 3
    expect(snap7.skillEffectiveness.first.skillTitle, 'TIPP Cold Reset');
    expect(snap7.skillEffectiveness.first.averageDrop, 6.0);
    expect(snap7.distortionFrequencies.length, 2);
    expect(snap7.loggedDiaryDays, 3);
    expect(snap7.sleepDistressCorrelation, closeTo(-1.0, 0.001));

    // 30-day window picks up the 20-day-old thought record too.
    final snap30 = computeInsightsSnapshot(
      days: 30,
      thoughtRecords: thoughts,
      skillLogs: skillLogs,
      diaryCards: diaryCards,
      now: now,
    );
    expect(snap30.totalSessions, 4);
    expect(snap30.distortionFrequencies.first.name, 'Catastrophizing');
    expect(snap30.distortionFrequencies.first.count, 2);
  });

  testWidgets('InsightsScreen renders charts and switches 7D / 30D / 90D ranges',
      (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final now = DateTime.now();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          allThoughtRecordsProvider.overrideWith(
            (_) => Stream.value([
              ThoughtRecord(
                id: 1,
                uuid: 'wt1',
                updatedAt: 1,
                createdAt: now.subtract(const Duration(days: 1)),
                triggerSituation: 'Meeting',
                automaticThought: 'I messed up',
                distortions: const ['Catastrophizing'],
                balancedAlternative: 'It went fine overall.',
                sudsBefore: 7,
                sudsAfter: 3,
              ),
              ThoughtRecord(
                id: 2,
                uuid: 'wt2',
                updatedAt: 2,
                createdAt: now.subtract(const Duration(days: 2)),
                triggerSituation: 'Email',
                automaticThought: 'Ignored',
                distortions: const ['Mind Reading'],
                balancedAlternative: 'They may just be busy.',
                sudsBefore: 6,
                sudsAfter: 2,
              ),
            ]),
          ),
          allSkillSessionLogsProvider.overrideWith((_) => Stream.value(const [])),
          allDiaryCardsProvider.overrideWith((_) => Stream.value(const [])),
          allDiaryEntriesProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: const MaterialApp(home: Scaffold(body: InsightsScreen())),
      ),
    );

    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();

    expect(find.text('Insights & Trends'), findsOneWidget);
    expect(find.text('Distress (SUDS 0–10) Before vs. After'), findsOneWidget);

    await tester.tap(find.text('7D'));
    await tester.pump();
    await tester.tap(find.text('90D'));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Average SUDS Reduction per Skill'),
      250,
    );
    expect(find.text('Average SUDS Reduction per Skill'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Most Frequent Cognitive Distortions'),
      250,
    );
    expect(find.text('Most Frequent Cognitive Distortions'), findsOneWidget);

    await tester.runAsync(() => db.close());
  });
}
