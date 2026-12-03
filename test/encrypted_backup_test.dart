import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/backup/auto_backup_service.dart';
import 'package:mind_toolkit/core/backup/encrypted_backup.dart';
import 'package:mind_toolkit/core/backup/json_export.dart';
import 'package:mind_toolkit/core/database/app_database.dart';
import 'package:mind_toolkit/core/security/secret_store.dart';
import 'package:path/path.dart' as p;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const codec = EncryptedBackupCodec(defaultIterations: 1000);

  test('EncryptedBackupCodec round-trip, wrong passphrase, and tamper check',
      () async {
    const sample = '{"app":"mind_toolkit","schemaVersion":2,"diaryEntries":[]}';
    final encrypted = await codec.encrypt(sample, 'correct-horse-battery');

    expect(codec.isEncryptedEnvelope(encrypted), isTrue);
    expect(encrypted.contains('diaryEntries'), isFalse);

    final decrypted = await codec.decrypt(encrypted, 'correct-horse-battery');
    expect(decrypted, sample);

    await expectLater(
      () => codec.decrypt(encrypted, 'wrong-passphrase'),
      throwsA(isA<InvalidBackupPassphraseException>()),
    );

    // Tamper with ciphertext
    final map = jsonDecode(encrypted) as Map<String, dynamic>;
    final bytes = base64Decode(map['ciphertext'] as String);
    bytes[0] = bytes[0] ^ 0xFF;
    map['ciphertext'] = base64Encode(bytes);
    await expectLater(
      () => codec.decrypt(jsonEncode(map), 'correct-horse-battery'),
      throwsA(isA<InvalidBackupPassphraseException>()),
    );
  });

  test('Conflict-safe UUID merge keeps newest updatedAt and inserts new records',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    // Local DB has two records: one older than incoming, one newer than incoming.
    await db.insertDiaryEntry(
      DiaryEntriesCompanion.insert(
        uuid: const Value('uuid-update-me'),
        updatedAt: const Value(1000),
        notes: const Value('Old local note'),
      ),
    );
    await db.insertDiaryEntry(
      DiaryEntriesCompanion.insert(
        uuid: const Value('uuid-keep-mine'),
        updatedAt: const Value(5000),
        notes: const Value('Newer local note'),
      ),
    );

    final incomingJson = jsonEncode({
      'app': 'mind_toolkit',
      'schemaVersion': 2,
      'diaryEntries': [
        {
          'uuid': 'uuid-update-me',
          'updatedAt': 2000,
          'entryDate': '2026-12-03T10:00:00.000Z',
          'anxiety': 1,
          'anger': 0,
          'sadness': 0,
          'calm': 5,
          'skillsUsed': ['Paced Breathing'],
          'notes': 'Newer synced note',
        },
        {
          'uuid': 'uuid-keep-mine',
          'updatedAt': 3000,
          'entryDate': '2026-12-03T09:00:00.000Z',
          'anxiety': 5,
          'anger': 5,
          'sadness': 5,
          'calm': 0,
          'skillsUsed': [],
          'notes': 'Stale synced note',
        },
        {
          'uuid': 'uuid-brand-new',
          'updatedAt': 1500,
          'entryDate': '2026-12-03T08:00:00.000Z',
          'anxiety': 2,
          'anger': 0,
          'sadness': 1,
          'calm': 3,
          'skillsUsed': [],
          'notes': 'Brand new synced entry',
        },
      ],
      'thoughtRecords': [],
      'safetyPlanItems': [],
    });

    final summary = await BackupService(db).mergeFromJsonString(incomingJson);
    expect(summary.inserted, 1);
    expect(summary.updated, 1);
    expect(summary.skipped, 1);

    final rows = await db.getAllDiaryEntries();
    final byUuid = {for (final r in rows) r.uuid: r};
    expect(byUuid.length, 3);
    expect(byUuid['uuid-update-me']!.notes, 'Newer synced note');
    expect(byUuid['uuid-update-me']!.updatedAt, 2000);
    expect(byUuid['uuid-keep-mine']!.notes, 'Newer local note');
    expect(byUuid['uuid-keep-mine']!.updatedAt, 5000);
    expect(byUuid['uuid-brand-new']!.notes, 'Brand new synced entry');
  });

  test('Rolling AutoBackupService keeps only newest N files', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final tempDir = Directory.systemTemp.createTempSync('mind_toolkit_auto_');
    addTearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    await db.insertDiaryEntry(
      DiaryEntriesCompanion.insert(notes: const Value('Auto-backup entry')),
    );

    final service = AutoBackupService(
      db: db,
      secretStore: InMemorySecretStore(),
      encryptedCodec: codec,
    );

    final baseTime = DateTime.utc(2026, 12, 1, 10, 0, 0);
    for (var i = 0; i < 6; i++) {
      await service.runAutoBackup(
        targetDir: tempDir,
        keepCount: 3,
        passphrase: 'auto-backup-pass',
        timestamp: baseTime.add(Duration(hours: i)),
      );
    }

    final remaining = tempDir
        .listSync()
        .whereType<File>()
        .map((f) => p.basename(f.path))
        .toList()
      ..sort();

    expect(remaining.length, 3);
    expect(remaining, [
      'mind_toolkit_auto_20261201_130000_000.mtbackup',
      'mind_toolkit_auto_20261201_140000_000.mtbackup',
      'mind_toolkit_auto_20261201_150000_000.mtbackup',
    ]);
  });
}
