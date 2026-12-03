import 'dart:convert';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/backup/json_export.dart';
import 'package:mind_toolkit/core/database/app_database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase sourceDb;
  late AppDatabase targetDb;

  setUp(() {
    sourceDb = AppDatabase(NativeDatabase.memory());
    targetDb = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await sourceDb.close();
    await targetDb.close();
  });

  test('BackupService JSON export/import round-trip preserves all tables',
      () async {
    final diaryDate = DateTime.utc(2026, 12, 1, 9, 30);
    final thoughtDate = DateTime.utc(2026, 12, 2, 14, 15);

    await sourceDb.insertDiaryEntry(
      DiaryEntriesCompanion.insert(
        entryDate: Value(diaryDate),
        anxiety: const Value(3),
        anger: const Value(1),
        sadness: const Value(2),
        calm: const Value(4),
        skillsUsed: const Value(['TIPP', 'Radical Acceptance']),
        notes: const Value('Cold water helped reset.'),
      ),
    );
    await sourceDb.insertThoughtRecord(
      ThoughtRecordsCompanion.insert(
        createdAt: Value(thoughtDate),
        triggerSituation: 'Delayed reply from friend',
        automaticThought: 'They are upset with me.',
        distortions: const Value(['Mind Reading', 'Fortune Telling']),
        balancedAlternative: 'People get busy; I have no evidence of conflict.',
        intensityBefore: const Value(75),
        intensityAfter: const Value(30),
      ),
    );
    await sourceDb.upsertSafetyPlanItem(
      SafetyPlanItemsCompanion.insert(
        category: 'contact',
        title: 'Call Sam',
        details: const Value('555-0199'),
        sortOrder: const Value(1),
      ),
    );

    final jsonString = await BackupService(sourceDb).buildBackupJsonString();
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    expect(decoded['app'], 'mind_toolkit');
    expect(decoded['schemaVersion'], 3);

    final importedCount =
        await BackupService(targetDb).importFromJsonString(jsonString);
    expect(importedCount, 3);

    final importedDiary = await targetDb.getAllDiaryEntries();
    expect(importedDiary.length, 1);
    expect(importedDiary.single.entryDate.toUtc(), diaryDate);
    expect(importedDiary.single.anxiety, 3);
    expect(importedDiary.single.anger, 1);
    expect(importedDiary.single.sadness, 2);
    expect(importedDiary.single.calm, 4);
    expect(importedDiary.single.skillsUsed, ['TIPP', 'Radical Acceptance']);
    expect(importedDiary.single.notes, 'Cold water helped reset.');

    final importedThoughts = await targetDb.getAllThoughtRecords();
    expect(importedThoughts.length, 1);
    expect(importedThoughts.single.createdAt.toUtc(), thoughtDate);
    expect(importedThoughts.single.triggerSituation, 'Delayed reply from friend');
    expect(importedThoughts.single.distortions, ['Mind Reading', 'Fortune Telling']);
    expect(importedThoughts.single.intensityBefore, 75);
    expect(importedThoughts.single.intensityAfter, 30);

    final importedSafety = await targetDb.getAllSafetyPlanItems();
    expect(importedSafety.length, 1);
    expect(importedSafety.single.category, 'contact');
    expect(importedSafety.single.title, 'Call Sam');
    expect(importedSafety.single.details, '555-0199');
    expect(importedSafety.single.sortOrder, 1);
  });

  test('Merge vs replaceExisting import behavior', () async {
    await sourceDb.insertDiaryEntry(
      DiaryEntriesCompanion.insert(notes: const Value('From backup')),
    );
    final jsonString = await BackupService(sourceDb).buildBackupJsonString();

    await targetDb.insertDiaryEntry(
      DiaryEntriesCompanion.insert(notes: const Value('Already local')),
    );

    // Merge preserves pre-existing local record.
    final mergedCount = await BackupService(targetDb)
        .importFromJsonString(jsonString, replaceExisting: false);
    expect(mergedCount, 1);
    expect((await targetDb.getAllDiaryEntries()).length, 2);

    // Replace wipes pre-existing records and leaves only backup records.
    final replacedCount = await BackupService(targetDb)
        .importFromJsonString(jsonString, replaceExisting: true);
    expect(replacedCount, 1);
    final entries = await targetDb.getAllDiaryEntries();
    expect(entries.length, 1);
    expect(entries.single.notes, 'From backup');
  });

  test('Rejects invalid or non-mind_toolkit backup JSON', () async {
    await expectLater(
      () => BackupService(targetDb).importFromJsonString('{"app":"other"}'),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      () => BackupService(targetDb).importFromJsonString('[]'),
      throwsA(isA<FormatException>()),
    );
  });
}
