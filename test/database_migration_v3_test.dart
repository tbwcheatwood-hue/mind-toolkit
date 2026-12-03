import 'dart:io';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mind_toolkit_v3_mig_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('Migrates v2 SQLite database to v3 cleanly and preserves v2 rows',
      () async {
    final dbFile = File(p.join(tempDir.path, 'v2.sqlite'));
    final raw = sqlite3.sqlite3.open(dbFile.path);
    raw.execute('''
      CREATE TABLE diary_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        entry_date TEXT NOT NULL,
        anxiety INTEGER NOT NULL DEFAULT 0,
        anger INTEGER NOT NULL DEFAULT 0,
        sadness INTEGER NOT NULL DEFAULT 0,
        calm INTEGER NOT NULL DEFAULT 0,
        skills_used TEXT NOT NULL DEFAULT '[]',
        notes TEXT
      );
      CREATE TABLE thought_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        trigger_situation TEXT NOT NULL,
        automatic_thought TEXT NOT NULL,
        distortions TEXT NOT NULL DEFAULT '[]',
        balanced_alternative TEXT NOT NULL,
        intensity_before INTEGER,
        intensity_after INTEGER
      );
      CREATE TABLE safety_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        category TEXT NOT NULL,
        title TEXT NOT NULL,
        details TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE app_meta (
        key TEXT NOT NULL PRIMARY KEY,
        value TEXT NOT NULL
      );
    ''');
    raw.execute(
      "INSERT INTO thought_records (uuid, updated_at, created_at, trigger_situation, automatic_thought, balanced_alternative, intensity_before, intensity_after) "
      "VALUES ('tr-v2', 1796112000000, '2026-12-01T12:00:00.000Z', 'v2 trigger', 'v2 thought', 'v2 balanced', 70, 30);",
    );
    raw.execute('PRAGMA user_version = 2;');
    raw.close();

    final db = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db.close);

    final thoughts = await db.getAllThoughtRecords();
    expect(thoughts.length, 1);
    expect(thoughts.single.uuid, 'tr-v2');
    expect(thoughts.single.sudsBefore, isNull);
    expect(thoughts.single.sudsAfter, isNull);
    expect(thoughts.single.intensityBefore, 70);

    // Confirm all 4 new tables are usable immediately after migration.
    await db.insertSkillSessionLog(
      SkillSessionLogsCompanion.insert(
        skillId: 'dbt-tipp',
        skillTitle: 'TIPP',
        source: 'sos',
        sudsBefore: const Value(8),
        sudsAfter: const Value(4),
      ),
    );
    await db.upsertDiaryCardByDate(
      DiaryCardsCompanion.insert(cardDate: '2026-12-03', anxiety: const Value(2)),
    );
    final skillId = await db.insertCustomSkill(
      CustomSkillsCompanion.insert(
        title: 'Walk Outside',
        category: 'Custom',
        summary: 'Fresh air reset',
      ),
    );
    final custom = (await db.getAllCustomSkills()).single;
    expect(custom.id, skillId);
    await db.togglePinSkill(custom.uuid);

    expect((await db.getAllSkillSessionLogs()).length, 1);
    expect((await db.getAllDiaryCards()).length, 1);
    expect((await db.getAllPinnedSkills()).length, 1);
  });
}
