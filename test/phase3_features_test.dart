import 'dart:convert';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/backup/json_export.dart';
import 'package:mind_toolkit/core/database/app_database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('SkillSessionLogs records pre/post SUDS delta', () async {
    final id = await db.insertSkillSessionLog(
      SkillSessionLogsCompanion.insert(
        skillId: 'sos-breathing',
        skillTitle: 'Paced Breathing',
        source: 'sos',
        sudsBefore: const Value(8),
        sudsAfter: const Value(4),
        durationSeconds: const Value(120),
      ),
    );

    final logs = await db.watchAllSkillSessionLogs().first;
    expect(logs.length, 1);
    expect(logs.single.id, id);
    expect(logs.single.sudsBefore, 8);
    expect(logs.single.sudsAfter, 4);
    expect(logs.single.source, 'sos');

    await db.deleteSkillSessionLog(id);
    expect(await db.getAllSkillSessionLogs(), isEmpty);
  });

  test('DiaryCards upserts one editable card per calendar date', () async {
    await db.upsertDiaryCardByDate(
      DiaryCardsCompanion.insert(
        cardDate: '2026-12-03',
        sleepHours: const Value(6.5),
        anxiety: const Value(4),
        shame: const Value(2),
        urgeAvoid: const Value(3),
        skillsPracticed: const Value(['TIPP']),
        notes: const Value('First entry'),
      ),
    );

    // Upserting same cardDate updates existing row rather than inserting a second.
    await db.upsertDiaryCardByDate(
      DiaryCardsCompanion.insert(
        cardDate: '2026-12-03',
        sleepHours: const Value(7.5),
        anxiety: const Value(2),
        joy: const Value(4),
        skillsPracticed: const Value(['TIPP', 'DEAR MAN']),
        notes: const Value('Updated evening entry'),
      ),
    );

    final cards = await db.getAllDiaryCards();
    expect(cards.length, 1);
    expect(cards.single.cardDate, '2026-12-03');
    expect(cards.single.sleepHours, 7.5);
    expect(cards.single.anxiety, 2);
    expect(cards.single.joy, 4);
    expect(cards.single.skillsPracticed, ['TIPP', 'DEAR MAN']);
    expect(cards.single.notes, 'Updated evening entry');
  });

  test('CustomSkills CRUD and PinnedSkills toggling + cascade unpin', () async {
    final skillRowId = await db.insertCustomSkill(
      CustomSkillsCompanion.insert(
        title: 'Ice Cube Hold',
        category: 'Custom',
        summary: 'Hold ice for 30s',
        whenToUse: const Value('Panic'),
        steps: const Value(['Grab ice', 'Breathe slowly']),
      ),
    );

    final custom = (await db.getAllCustomSkills()).single;
    expect(custom.id, skillRowId);

    await db.updateCustomSkillById(
      id: skillRowId,
      title: 'Ice Cube Reset',
      category: 'DBT Distress Tolerance',
      summary: 'Hold ice for 30s while exhaling',
      whenToUse: 'High panic',
      steps: const ['Grab ice', 'Exhale 6s'],
    );
    expect((await db.getAllCustomSkills()).single.title, 'Ice Cube Reset');

    // Pin both bundled skill and custom skill.
    expect(await db.togglePinSkill('dbt-tipp'), isTrue);
    expect(await db.togglePinSkill(custom.uuid), isTrue);
    expect((await db.getAllPinnedSkills()).length, 2);

    // Deleting custom skill removes its pin cleanly.
    await db.deleteCustomSkill(skillRowId);
    expect(await db.getAllCustomSkills(), isEmpty);
    final remainingPins = await db.getAllPinnedSkills();
    expect(remainingPins.length, 1);
    expect(remainingPins.single.skillRef, 'dbt-tipp');

    // Unpinning bundled skill returns false.
    expect(await db.togglePinSkill('dbt-tipp'), isFalse);
    expect(await db.getAllPinnedSkills(), isEmpty);
  });

  test('v3 backup round-trip and merge preserve SUDS, DiaryCards, CustomSkills, and PinnedSkills',
      () async {
    final targetDb = AppDatabase(NativeDatabase.memory());
    addTearDown(targetDb.close);

    await db.insertThoughtRecord(
      ThoughtRecordsCompanion.insert(
        triggerSituation: 'Deadline',
        automaticThought: 'I will fail',
        balancedAlternative: 'I can tackle one piece at a time.',
        sudsBefore: const Value(8),
        sudsAfter: const Value(3),
      ),
    );
    await db.insertSkillSessionLog(
      SkillSessionLogsCompanion.insert(
        skillId: 'dbt-tipp',
        skillTitle: 'TIPP',
        source: 'library',
        sudsBefore: const Value(7),
        sudsAfter: const Value(3),
      ),
    );
    await db.upsertDiaryCardByDate(
      DiaryCardsCompanion.insert(
        cardDate: '2026-12-02',
        sleepHours: const Value(8.0),
        anxiety: const Value(1),
        joy: const Value(4),
      ),
    );
    await db.insertCustomSkill(
      CustomSkillsCompanion.insert(
        title: 'Tea Break',
        category: 'Custom',
        summary: 'Slow sensory break',
      ),
    );
    await db.togglePinSkill('dbt-tipp');

    final jsonString = await BackupService(db).buildBackupJsonString();
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    expect(decoded['schemaVersion'], 4);

    final summary = await BackupService(targetDb).mergeFromJsonString(jsonString);
    expect(summary.inserted, 5);

    expect((await targetDb.getAllThoughtRecords()).single.sudsBefore, 8);
    expect((await targetDb.getAllThoughtRecords()).single.sudsAfter, 3);
    expect((await targetDb.getAllSkillSessionLogs()).single.skillTitle, 'TIPP');
    expect((await targetDb.getAllDiaryCards()).single.cardDate, '2026-12-02');
    expect((await targetDb.getAllCustomSkills()).single.title, 'Tea Break');
    expect((await targetDb.getAllPinnedSkills()).single.skillRef, 'dbt-tipp');
  });
}
