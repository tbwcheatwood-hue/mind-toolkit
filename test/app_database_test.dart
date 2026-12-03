import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('schemaVersion is 4 and fresh database initializes cleanly', () async {
    expect(db.schemaVersion, 4);
    expect(await db.getAllDiaryEntries(), isEmpty);
    expect(await db.getAllThoughtRecords(), isEmpty);
    expect(await db.getAllSafetyPlanItems(), isEmpty);
    expect(await db.getAllSkillSessionLogs(), isEmpty);
    expect(await db.getAllDiaryCards(), isEmpty);
    expect(await db.getAllCustomSkills(), isEmpty);
    expect(await db.getAllPinnedSkills(), isEmpty);
    expect(await db.getMeta('missing_key'), isNull);
  });

  test('new records auto-populate uuid and UTC updatedAt', () async {
    await db.insertDiaryEntry(DiaryEntriesCompanion.insert(anxiety: const Value(2)));
    await db.insertThoughtRecord(
      ThoughtRecordsCompanion.insert(
        triggerSituation: 'T',
        automaticThought: 'A',
        balancedAlternative: 'B',
      ),
    );
    await db.upsertSafetyPlanItem(
      SafetyPlanItemsCompanion.insert(category: 'contact', title: 'Friend'),
    );

    final d = (await db.getAllDiaryEntries()).single;
    final t = (await db.getAllThoughtRecords()).single;
    final s = (await db.getAllSafetyPlanItems()).single;

    expect(d.uuid.length, greaterThanOrEqualTo(32));
    expect(t.uuid.length, greaterThanOrEqualTo(32));
    expect(s.uuid.length, greaterThanOrEqualTo(32));
    expect(d.updatedAt, greaterThan(0));
    expect(t.updatedAt, greaterThan(0));
    expect(s.updatedAt, greaterThan(0));
  });

  test('AppMeta setMeta and getMeta support insert and upsert', () async {
    await db.setMeta('disclaimer_accepted', 'false');
    expect(await db.getMeta('disclaimer_accepted'), 'false');

    await db.setMeta('disclaimer_accepted', 'true');
    expect(await db.getMeta('disclaimer_accepted'), 'true');
  });

  test('DiaryEntries CRUD, recent cutoff, and ordering', () async {
    final now = DateTime.now();
    final oldId = await db.insertDiaryEntry(
      DiaryEntriesCompanion.insert(
        entryDate: Value(now.subtract(const Duration(days: 12))),
        anxiety: const Value(4),
        anger: const Value(2),
        sadness: const Value(3),
        calm: const Value(1),
        skillsUsed: const Value(['TIPP']),
        notes: const Value('Older than 7 days'),
      ),
    );
    final recentId = await db.insertDiaryEntry(
      DiaryEntriesCompanion.insert(
        entryDate: Value(now.subtract(const Duration(days: 1))),
        anxiety: const Value(2),
        anger: const Value(0),
        sadness: const Value(1),
        calm: const Value(4),
        skillsUsed: const Value(['Paced Breathing', '5-4-3-2-1']),
        notes: const Value('Slept well'),
      ),
    );

    final all = await db.getAllDiaryEntries();
    expect(all.length, 2);

    final recent = await db.watchRecentDiaryEntries(days: 7).first;
    expect(recent.length, 1);
    expect(recent.single.id, recentId);
    expect(recent.single.skillsUsed, ['Paced Breathing', '5-4-3-2-1']);
    expect(recent.single.notes, 'Slept well');

    final watchedAll = await db.watchAllDiaryEntries().first;
    expect(watchedAll.map((e) => e.id).toList(), [recentId, oldId]);

    await db.deleteDiaryEntry(oldId);
    expect((await db.getAllDiaryEntries()).length, 1);
  });

  test('ThoughtRecords CRUD preserves distortions list and distress ratings',
      () async {
    final id = await db.insertThoughtRecord(
      ThoughtRecordsCompanion.insert(
        triggerSituation: 'Missed a bus',
        automaticThought: 'The whole day is ruined.',
        distortions: const Value(['Catastrophizing', 'All-or-Nothing']),
        balancedAlternative: 'One delay is annoying, not a ruined day.',
        intensityBefore: const Value(80),
        intensityAfter: const Value(35),
      ),
    );

    final records = await db.watchAllThoughtRecords().first;
    expect(records.length, 1);
    final r = records.single;
    expect(r.id, id);
    expect(r.triggerSituation, 'Missed a bus');
    expect(r.distortions, ['Catastrophizing', 'All-or-Nothing']);
    expect(r.intensityBefore, 80);
    expect(r.intensityAfter, 35);

    await db.deleteThoughtRecord(id);
    expect(await db.getAllThoughtRecords(), isEmpty);
  });

  test('SafetyPlanItems upsert, category/sortOrder sorting, and delete',
      () async {
    final id1 = await db.upsertSafetyPlanItem(
      SafetyPlanItemsCompanion.insert(
        category: 'warning_sign',
        title: 'Racing thoughts at night',
        sortOrder: const Value(2),
      ),
    );
    final id2 = await db.upsertSafetyPlanItem(
      SafetyPlanItemsCompanion.insert(
        category: 'contact',
        title: 'Call Alex',
        details: const Value('555-0142'),
        sortOrder: const Value(1),
      ),
    );

    // Update existing item by id
    await db.upsertSafetyPlanItem(
      SafetyPlanItemsCompanion(
        id: Value(id1),
        category: const Value('warning_sign'),
        title: const Value('Racing thoughts & tight chest'),
        sortOrder: const Value(1),
      ),
    );

    final items = await db.watchAllSafetyPlanItems().first;
    expect(items.length, 2);
    // 'contact' sorts before 'warning_sign'
    expect(items.first.id, id2);
    expect(items.first.details, '555-0142');
    expect(items.last.title, 'Racing thoughts & tight chest');

    await db.deleteSafetyPlanItem(id2);
    expect((await db.getAllSafetyPlanItems()).length, 1);
  });

  test('importBackupData supports merge and replaceExisting modes', () async {
    await db.insertDiaryEntry(
      DiaryEntriesCompanion.insert(notes: const Value('Existing diary')),
    );

    await db.importBackupData(
      diary: [
        DiaryEntriesCompanion.insert(notes: const Value('Imported diary')),
      ],
      thoughts: [
        ThoughtRecordsCompanion.insert(
          triggerSituation: 'Trigger',
          automaticThought: 'Thought',
          balancedAlternative: 'Balanced',
        ),
      ],
      safetyPlan: [
        SafetyPlanItemsCompanion.insert(
          category: 'safe_place',
          title: 'Local library',
        ),
      ],
      replaceExisting: false,
    );

    expect((await db.getAllDiaryEntries()).length, 2);
    expect((await db.getAllThoughtRecords()).length, 1);
    expect((await db.getAllSafetyPlanItems()).length, 1);

    await db.importBackupData(
      diary: [
        DiaryEntriesCompanion.insert(notes: const Value('Replacement diary')),
      ],
      thoughts: const [],
      safetyPlan: const [],
      replaceExisting: true,
    );

    final afterReplace = await db.getAllDiaryEntries();
    expect(afterReplace.length, 1);
    expect(afterReplace.single.notes, 'Replacement diary');
    expect(await db.getAllThoughtRecords(), isEmpty);
    expect(await db.getAllSafetyPlanItems(), isEmpty);
  });
}
