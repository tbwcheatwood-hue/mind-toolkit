import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

const List<int> _sqliteHeaderBytes = [
  0x53, 0x51, 0x4c, 0x69, 0x74, 0x65, 0x20, 0x66,
  0x6f, 0x72, 0x6d, 0x61, 0x74, 0x20, 0x33, 0x00,
];

final RegExp _hex64Pattern = RegExp(r'^[0-9a-fA-F]{64}$');

String _quoteIdentifier(String identifier) =>
    '"${identifier.replaceAll('"', '""')}"';

/// Returns true iff [file] exists and begins with the unencrypted SQLite3 magic header.
bool isPlaintextSqliteFile(File file) {
  if (!file.existsSync()) return false;
  final raf = file.openSync(mode: FileMode.read);
  try {
    if (raf.lengthSync() < _sqliteHeaderBytes.length) return false;
    final header = raf.readSync(_sqliteHeaderBytes.length);
    if (header.length < _sqliteHeaderBytes.length) return false;
    for (var i = 0; i < _sqliteHeaderBytes.length; i++) {
      if (header[i] != _sqliteHeaderBytes[i]) return false;
    }
    return true;
  } finally {
    raf.closeSync();
  }
}

/// Applies SQLCipher v4 cipher settings and 256-bit raw hex key to [db],
/// then verifies read access against `sqlite_master`.
void applySqlCipherKey(sqlite3.Database db, String hexKey) {
  if (!_hex64Pattern.hasMatch(hexKey)) {
    throw ArgumentError.value(
      hexKey,
      'hexKey',
      'SQLCipher hex key must be exactly 64 hexadecimal characters.',
    );
  }
  db.execute("PRAGMA cipher = 'sqlcipher';");
  db.execute('PRAGMA legacy = 4;');
  db.execute("PRAGMA key = \"x'$hexKey'\";");
  // Force page read to validate key immediately.
  db.select('SELECT count(*) FROM sqlite_master;');
}

Map<String, int> _readTableCounts(sqlite3.Database db, List<String> tables) {
  final counts = <String, int>{};
  for (final table in tables) {
    final res = db.select('SELECT count(*) AS cnt FROM ${_quoteIdentifier(table)};');
    counts[table] = res.first['cnt'] as int;
  }
  return counts;
}

void _deleteSidecars(File dbFile) {
  for (final suffix in ['-wal', '-shm', '-journal']) {
    final sidecar = File('${dbFile.path}$suffix');
    if (sidecar.existsSync()) {
      sidecar.deleteSync();
    }
  }
}

/// Safely migrates an existing unencrypted SQLite file at [dbFile] to a
/// SQLCipher-encrypted database using [hexKey].
///
/// Steps:
/// 1. Checkpoints WAL and records source `user_version` + per-table row counts.
/// 2. Backs up original plaintext file to `<db>.unencrypted.bak`.
/// 3. Copies schema + all table rows into `<db>.encrypted.tmp` with SQLCipher.
/// 4. Reopens `<db>.encrypted.tmp` encrypted and verifies header, `user_version`,
///    and every table's row count before replacing [dbFile].
/// 5. Deletes `.unencrypted.bak` only after verified replacement succeeds.
Future<bool> migratePlaintextDatabaseIfNeeded({
  required File dbFile,
  required String hexKey,
}) async {
  if (!dbFile.existsSync() || !isPlaintextSqliteFile(dbFile)) {
    return false;
  }

  final backupFile = File('${dbFile.path}.unencrypted.bak');
  final tempEncryptedFile = File('${dbFile.path}.encrypted.tmp');

  // 1. Inspect source plaintext DB and checkpoint any WAL frames.
  final plainInspect = sqlite3.sqlite3.open(dbFile.path);
  late int sourceVersion;
  late List<({String type, String name, String sql})> schemaObjects;
  late List<String> tableNames;
  late Map<String, int> sourceCounts;
  try {
    plainInspect.execute('PRAGMA wal_checkpoint(TRUNCATE);');
    sourceVersion =
        plainInspect.select('PRAGMA user_version;').first.columnAt(0) as int;

    final masterRows = plainInspect.select(
      "SELECT type, name, sql FROM sqlite_master "
      "WHERE sql IS NOT NULL AND name NOT LIKE 'sqlite_%' "
      "ORDER BY CASE type "
      "WHEN 'table' THEN 0 "
      "WHEN 'index' THEN 1 "
      "WHEN 'trigger' THEN 2 "
      "ELSE 3 END, rowid;",
    );
    schemaObjects = [
      for (final r in masterRows)
        (
          type: r['type'] as String,
          name: r['name'] as String,
          sql: r['sql'] as String,
        ),
    ];
    tableNames = schemaObjects
        .where((o) => o.type == 'table')
        .map((o) => o.name)
        .toList();
    sourceCounts = _readTableCounts(plainInspect, tableNames);
  } finally {
    plainInspect.close();
  }

  // 2. Back up original plaintext database before touching anything.
  if (backupFile.existsSync()) {
    backupFile.deleteSync();
  }
  await dbFile.copy(backupFile.path);

  if (tempEncryptedFile.existsSync()) {
    tempEncryptedFile.deleteSync();
  }
  _deleteSidecars(tempEncryptedFile);

  try {
    // 3. Copy schema and rows from backup plaintext DB -> encrypted temp DB.
    final plainSource = sqlite3.sqlite3.open(
      backupFile.path,
      mode: sqlite3.OpenMode.readOnly,
    );
    final encTarget = sqlite3.sqlite3.open(tempEncryptedFile.path);
    try {
      applySqlCipherKey(encTarget, hexKey);
      encTarget.execute('BEGIN TRANSACTION;');
      try {
        for (final obj in schemaObjects) {
          if (obj.type == 'table') {
            encTarget.execute(obj.sql);
          }
        }
        for (final table in tableNames) {
          final rows = plainSource.select('SELECT * FROM ${_quoteIdentifier(table)};');
          if (rows.isEmpty) continue;
          final cols = rows.columnNames;
          final colList = cols.map(_quoteIdentifier).join(', ');
          final placeholders = List.filled(cols.length, '?').join(', ');
          final stmt = encTarget.prepare(
            'INSERT INTO ${_quoteIdentifier(table)} ($colList) VALUES ($placeholders);',
          );
          try {
            for (final row in rows) {
              final args = <Object?>[
                for (var i = 0; i < cols.length; i++) row.columnAt(i),
              ];
              stmt.execute(args);
            }
          } finally {
            stmt.close();
          }
        }
        for (final obj in schemaObjects) {
          if (obj.type != 'table') {
            encTarget.execute(obj.sql);
          }
        }
        encTarget.execute('PRAGMA user_version = $sourceVersion;');
        encTarget.execute('COMMIT;');
      } catch (_) {
        encTarget.execute('ROLLBACK;');
        rethrow;
      }
    } finally {
      plainSource.close();
      encTarget.close();
    }

    // 4. Verify encrypted temp DB before replacing original.
    if (isPlaintextSqliteFile(tempEncryptedFile)) {
      throw const FileSystemException(
        'Encrypted migration output still has plaintext SQLite header.',
      );
    }

    final verifyTemp = sqlite3.sqlite3.open(
      tempEncryptedFile.path,
      mode: sqlite3.OpenMode.readOnly,
    );
    try {
      applySqlCipherKey(verifyTemp, hexKey);
      final targetVersion =
          verifyTemp.select('PRAGMA user_version;').first.columnAt(0) as int;
      if (targetVersion != sourceVersion) {
        throw StateError(
          'Migrated user_version mismatch ($targetVersion != $sourceVersion).',
        );
      }
      final targetCounts = _readTableCounts(verifyTemp, tableNames);
      for (final table in tableNames) {
        if (targetCounts[table] != sourceCounts[table]) {
          throw StateError(
            'Row count mismatch on $table during encryption migration '
            '(${targetCounts[table]} != ${sourceCounts[table]}).',
          );
        }
      }
    } finally {
      verifyTemp.close();
    }

    // 5. Replace original file atomically and verify final file.
    _deleteSidecars(dbFile);
    if (dbFile.existsSync()) {
      dbFile.deleteSync();
    }
    tempEncryptedFile.renameSync(dbFile.path);

    final verifyFinal = sqlite3.sqlite3.open(
      dbFile.path,
      mode: sqlite3.OpenMode.readOnly,
    );
    try {
      applySqlCipherKey(verifyFinal, hexKey);
      final finalCounts = _readTableCounts(verifyFinal, tableNames);
      for (final table in tableNames) {
        if (finalCounts[table] != sourceCounts[table]) {
          throw StateError('Final encrypted verification mismatch on $table.');
        }
      }
    } finally {
      verifyFinal.close();
    }

    if (backupFile.existsSync()) {
      backupFile.deleteSync();
    }
    return true;
  } catch (e) {
    // Restore original plaintext DB if replacement failed midway.
    if (!dbFile.existsSync() && backupFile.existsSync()) {
      backupFile.copySync(dbFile.path);
    }
    if (tempEncryptedFile.existsSync()) {
      tempEncryptedFile.deleteSync();
    }
    rethrow;
  }
}

/// Resolves the default local SQLite database file path matching `drift_flutter`.
Future<File> defaultDatabaseFile() async {
  final docsDir = await getApplicationDocumentsDirectory();
  if (!docsDir.existsSync()) {
    docsDir.createSync(recursive: true);
  }
  return File(p.join(docsDir.path, 'mind_toolkit_local.sqlite'));
}

/// Opens a Drift [QueryExecutor] backed by SQLCipher (`sqlite3mc`), automatically
/// migrating any existing plaintext SQLite file at [dbFile] first.
Future<QueryExecutor> openEncryptedExecutor({
  required File dbFile,
  required String hexKey,
}) async {
  if (!dbFile.parent.existsSync()) {
    dbFile.parent.createSync(recursive: true);
  }
  await migratePlaintextDatabaseIfNeeded(dbFile: dbFile, hexKey: hexKey);
  return NativeDatabase(
    dbFile,
    setup: (rawDb) => applySqlCipherKey(rawDb, hexKey),
  );
}

/// Helper to encode diagnostic summary for unit tests if needed.
String encodeDebugHeaderHex(File file) {
  final bytes = file.readAsBytesSync().take(16).toList();
  return base64Encode(bytes);
}
