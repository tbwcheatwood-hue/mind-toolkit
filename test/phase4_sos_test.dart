import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/backup/json_export.dart';
import 'package:mind_toolkit/core/database/app_database.dart';
import 'package:mind_toolkit/core/database/database_provider.dart';
import 'package:mind_toolkit/features/sos/controllers/breathing_controller.dart';
import 'package:mind_toolkit/features/sos/controllers/tipp_timer_controller.dart';
import 'package:mind_toolkit/features/sos/sos_screen.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('BreathingController switches patterns, tracks cycles, and resets cleanly',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(breathingControllerProvider.notifier);
    expect(container.read(breathingControllerProvider).pattern, BreathPattern.box);
    expect(container.read(breathingControllerProvider).secondsLeft, 4);

    controller.toggleAudioVisualCue();
    controller.toggleHaptics();
    expect(container.read(breathingControllerProvider).audioVisualCue, isFalse);
    expect(container.read(breathingControllerProvider).hapticsEnabled, isFalse);

    controller.start();
    // Box breathing = 4+4+4+4 = 16s per full cycle.
    for (var i = 0; i < 16; i++) {
      controller.tickSecond();
    }
    final midState = container.read(breathingControllerProvider);
    expect(midState.completedCycles, 1);
    expect(midState.elapsedSeconds, 16);

    final summary = controller.finishAndReset();
    expect(summary.cycles, 1);
    expect(summary.elapsedSeconds, 16);
    expect(container.read(breathingControllerProvider).running, isFalse);

    controller.setPattern(BreathPattern.fourSevenEight);
    final fourSevenEight = container.read(breathingControllerProvider);
    expect(fourSevenEight.pattern, BreathPattern.fourSevenEight);
    expect(fourSevenEight.phases.length, 3);
    expect(fourSevenEight.phases[1].$2, 7);
  });

  test('TippTimerController selects presets and counts down to completion', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(tippTimerControllerProvider.notifier);
    expect(container.read(tippTimerControllerProvider).totalSeconds, 30);

    controller.selectPreset(TippPreset.exercise);
    expect(container.read(tippTimerControllerProvider).totalSeconds, 60);

    controller.selectPreset(TippPreset.temperature);
    controller.start();
    for (var i = 0; i < 30; i++) {
      controller.tickSecond();
    }
    final done = container.read(tippTimerControllerProvider);
    expect(done.completed, isTrue);
    expect(done.running, isFalse);
    expect(done.remainingSeconds, 0);

    controller.reset();
    expect(container.read(tippTimerControllerProvider).completed, isFalse);
    expect(container.read(tippTimerControllerProvider).remainingSeconds, 30);
  });

  test('SafetyPlanItems phone field persists through CRUD and v4 backup round-trip',
      () async {
    final sourceDb = AppDatabase(NativeDatabase.memory());
    final targetDb = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await sourceDb.close();
      await targetDb.close();
    });

    final id = await sourceDb.upsertSafetyPlanItem(
      SafetyPlanItemsCompanion.insert(
        category: 'contact',
        title: 'Jordan',
        details: const Value('Brother'),
        phone: const Value('555-0133'),
      ),
    );
    await sourceDb.updateSafetyPlanItemById(
      id: id,
      category: 'contact',
      title: 'Jordan',
      details: 'Brother (Evening)',
      phone: '555-0199',
    );

    final jsonString = await BackupService(sourceDb).buildBackupJsonString();
    final summary = await BackupService(targetDb).mergeFromJsonString(jsonString);
    expect(summary.inserted, 1);

    final restored = (await targetDb.getAllSafetyPlanItems()).single;
    expect(restored.title, 'Jordan');
    expect(restored.details, 'Brother (Evening)');
    expect(restored.phone, '555-0199');
  });

  testWidgets('SosScreen renders pinned Safety Plan banner, tabs, and 5-4-3-2-1 progress',
      (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          allSafetyPlanItemsProvider.overrideWith((_) => Stream.value(const [])),
          allCustomSkillsProvider.overrideWith((_) => Stream.value(const [])),
          pinnedSkillsProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: const MaterialApp(home: SosScreen()),
      ),
    );

    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();

    expect(find.text('Personal Safety Plan'), findsOneWidget);
    expect(find.text('Start Paced Breathing'), findsOneWidget);

    await tester.tap(find.text('5-4-3-2-1'));
    await tester.pump();

    expect(find.text('0 / 5 grounded'), findsOneWidget);
    await tester.tap(find.text('Things you can SEE'));
    await tester.pump();
    expect(find.text('1 / 5 grounded'), findsOneWidget);

    await tester.tap(find.text('TIPP & 988'));
    await tester.pump();
    expect(find.text('TIPP Quick-Action Timer'), findsOneWidget);

    await tester.runAsync(() => db.close());
  });
}
