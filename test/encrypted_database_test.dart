import 'dart:io';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/database/app_database.dart';
import 'package:mind_toolkit/core/database/encrypted_database_opener.dart';
import 'package:mind_toolkit/core/security/database_key_service.dart';
import 'package:mind_toolkit/core/security/secret_store.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const testHexKey =
      '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
  const wrongHexKey =
      'fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210';

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mind_toolkit_enc_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('SQLCipher opens encrypted DB, hides plaintext header, and rejects wrong key',
      () async {
    final dbFile = File(p.join(tempDir.path, 'encrypted.sqlite'));
    final executor = await openEncryptedExecutor(
      dbFile: dbFile,
      hexKey: testHexKey,
    );
    final db = AppDatabase(executor);

    await db.insertDiaryEntry(
      DiaryEntriesCompanion.insert(
        anxiety: const Value(3),
        notes: const Value('Encrypted secret note'),
      ),
    );
    await db.close();

    expect(dbFile.existsSync(), isTrue);
    expect(isPlaintextSqliteFile(dbFile), isFalse);

    // Wrong key must fail.
    final wrongDb = sqlite3.sqlite3.open(dbFile.path);
    expect(
      () => applySqlCipherKey(wrongDb, wrongHexKey),
      throwsA(anything),
    );
    wrongDb.close();

    // Correct key reads back data via AppDatabase.
    final reopenExecutor = await openEncryptedExecutor(
      dbFile: dbFile,
      hexKey: testHexKey,
    );
    final reopened = AppDatabase(reopenExecutor);
    final entries = await reopened.getAllDiaryEntries();
    expect(entries.length, 1);
    expect(entries.single.notes, 'Encrypted secret note');
    await reopened.close();
  });

  test('Automatically migrates existing plaintext SQLite DB to encrypted SQLCipher',
      () async {
    final dbFile = File(p.join(tempDir.path, 'legacy_plain.sqlite'));
    final plainDb = sqlite3.sqlite3.open(dbFile.path);
    plainDb.execute('''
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
    plainDb.execute(
      "INSERT INTO diary_entries (uuid, updated_at, entry_date, anxiety, notes) "
      "VALUES ('u-1', 1700000000000, '2026-12-01T10:00:00.000Z', 4, 'Plaintext before migration');",
    );
    plainDb.execute('PRAGMA user_version = 2;');
    plainDb.close();

    expect(isPlaintextSqliteFile(dbFile), isTrue);

    final executor = await openEncryptedExecutor(
      dbFile: dbFile,
      hexKey: testHexKey,
    );
    final db = AppDatabase(executor);
    final entries = await db.getAllDiaryEntries();
    expect(entries.length, 1);
    expect(entries.single.uuid, 'u-1');
    expect(entries.single.notes, 'Plaintext before migration');
    await db.close();

    expect(isPlaintextSqliteFile(dbFile), isFalse);
    expect(File('${dbFile.path}.unencrypted.bak').existsSync(), isFalse);
  });

  test('DatabaseKeyService uses secret store and falls back to passphrase when store fails',
      () async {
    // 1. Healthy secret store generates & persists 64-hex key.
    final store = InMemorySecretStore();
    final service = DatabaseKeyService(
      secretStore: store,
      supportDirectory: Directory(p.join(tempDir.path, 'support1')),
      kdfIterations: 1000,
    );
    final first = await service.resolveKey();
    expect(first.status, DatabaseKeyStatus.ready);
    expect(first.hexKey, matches(RegExp(r'^[0-9a-f]{64}$')));

    final second = await service.resolveKey();
    expect(second.status, DatabaseKeyStatus.ready);
    expect(second.hexKey, first.hexKey);

    // 2. Failing secret store triggers passphrase setup & unlock flow.
    final failingStore = InMemorySecretStore(throwOnAccess: true);
    final fallbackService = DatabaseKeyService(
      secretStore: failingStore,
      supportDirectory: Directory(p.join(tempDir.path, 'support2')),
      kdfIterations: 1000,
    );
    final setupRes = await fallbackService.resolveKey();
    expect(setupRes.status, DatabaseKeyStatus.passphraseSetupRequired);

    final derivedKey =
        await fallbackService.setupPassphraseFallback('my-strong-pass');
    expect(derivedKey, matches(RegExp(r'^[0-9a-f]{64}$')));

    final nextBoot = await fallbackService.resolveKey();
    expect(nextBoot.status, DatabaseKeyStatus.passphraseRequired);

    expect(await fallbackService.unlockWithPassphrase('wrong-pass'), isNull);
    expect(
      await fallbackService.unlockWithPassphrase('my-strong-pass'),
      derivedKey,
    );
  });
}
