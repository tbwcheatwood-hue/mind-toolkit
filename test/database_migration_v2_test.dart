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
    tempDir = Directory.systemTemp.createTempSync('mind_toolkit_v2_mig_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('Migrates raw v1 SQLite database to v2 with unique UUIDs and updatedAt',
      () async {
    final dbFile = File(p.join(tempDir.path, 'v1.sqlite'));
    final raw = sqlite3.sqlite3.open(dbFile.path);
    raw.execute('''
      CREATE TABLE diary_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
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
      "INSERT INTO diary_entries (entry_date, anxiety, notes) "
      "VALUES ('2026-12-01T10:00:00.000Z', 3, 'v1 diary note');",
    );
    raw.execute(
      "INSERT INTO thought_records (created_at, trigger_situation, automatic_thought, balanced_alternative) "
      "VALUES ('2026-12-01T11:30:00.000Z', 'v1 trigger', 'v1 auto', 'v1 balanced');",
    );
    raw.execute(
      "INSERT INTO safety_plan_items (category, title, details) "
      "VALUES ('contact', 'Call Jordan', '555-0100');",
    );
    raw.execute("INSERT INTO app_meta (key, value) VALUES ('disclaimer_accepted', 'true');");
    raw.execute('PRAGMA user_version = 1;');
    raw.close();

    final db = AppDatabase(NativeDatabase(dbFile));
    expect(await db.getMeta('disclaimer_accepted'), 'true');

    final diaries = await db.getAllDiaryEntries();
    final thoughts = await db.getAllThoughtRecords();
    final safety = await db.getAllSafetyPlanItems();

    expect(diaries.length, 1);
    expect(diaries.single.notes, 'v1 diary note');
    expect(diaries.single.uuid, isNotEmpty);
    expect(diaries.single.updatedAt,
        DateTime.parse('2026-12-01T10:00:00.000Z').millisecondsSinceEpoch);

    expect(thoughts.length, 1);
    expect(thoughts.single.triggerSituation, 'v1 trigger');
    expect(thoughts.single.uuid, isNotEmpty);
    expect(thoughts.single.updatedAt,
        DateTime.parse('2026-12-01T11:30:00.000Z').millisecondsSinceEpoch);

    expect(safety.length, 1);
    expect(safety.single.title, 'Call Jordan');
    expect(safety.single.uuid, isNotEmpty);
    expect(safety.single.updatedAt, greaterThan(0));

    // All generated UUIDs must be distinct.
    expect({diaries.single.uuid, thoughts.single.uuid, safety.single.uuid}.length, 3);
    await db.close();
  });
}
