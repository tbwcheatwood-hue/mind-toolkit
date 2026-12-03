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
    tempDir = Directory.systemTemp.createTempSync('mind_toolkit_v4_mig_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('Migrates v3 SQLite database to v4 adding SafetyPlanItems.phone cleanly',
      () async {
    final dbFile = File(p.join(tempDir.path, 'v3.sqlite'));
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
        intensity_after INTEGER,
        suds_before INTEGER,
        suds_after INTEGER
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
      CREATE TABLE skill_session_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        completed_at TEXT NOT NULL,
        skill_id TEXT NOT NULL,
        skill_title TEXT NOT NULL,
        source TEXT NOT NULL,
        suds_before INTEGER,
        suds_after INTEGER,
        duration_seconds INTEGER,
        notes TEXT
      );
      CREATE TABLE diary_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        card_date TEXT NOT NULL,
        sleep_hours REAL NOT NULL DEFAULT 7.0,
        anxiety INTEGER NOT NULL DEFAULT 0,
        anger INTEGER NOT NULL DEFAULT 0,
        sadness INTEGER NOT NULL DEFAULT 0,
        shame INTEGER NOT NULL DEFAULT 0,
        joy INTEGER NOT NULL DEFAULT 0,
        urge_withdraw INTEGER NOT NULL DEFAULT 0,
        urge_avoid INTEGER NOT NULL DEFAULT 0,
        urge_ruminate INTEGER NOT NULL DEFAULT 0,
        urge_snap INTEGER NOT NULL DEFAULT 0,
        skills_practiced TEXT NOT NULL DEFAULT '[]',
        notes TEXT
      );
      CREATE TABLE custom_skills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        summary TEXT NOT NULL,
        when_to_use TEXT NOT NULL DEFAULT '',
        steps TEXT NOT NULL DEFAULT '[]'
      );
      CREATE TABLE pinned_skills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        skill_ref TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      );
    ''');
    raw.execute(
      "INSERT INTO safety_plan_items (uuid, updated_at, category, title, details) "
      "VALUES ('sp-v3', 1796112000000, 'contact', 'Call Maya', 'Best friend');",
    );
    raw.execute('PRAGMA user_version = 3;');
    raw.close();

    final db = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db.close);

    final items = await db.getAllSafetyPlanItems();
    expect(items.length, 1);
    expect(items.single.uuid, 'sp-v3');
    expect(items.single.title, 'Call Maya');
    expect(items.single.phone, isNull);

    await db.updateSafetyPlanItemById(
      id: items.single.id,
      category: 'contact',
      title: 'Call Maya',
      details: 'Best friend',
      phone: '555-0188',
    );
    expect((await db.getAllSafetyPlanItems()).single.phone, '555-0188');
  });
}
