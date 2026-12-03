import 'dart:io';
import 'package:path/path.dart' as p;
import '../database/app_database.dart';
import '../security/secret_store.dart';
import 'encrypted_backup.dart';
import 'json_export.dart';

class AutoBackupConfig {
  const AutoBackupConfig({
    this.enabled = false,
    this.directoryPath = '',
    this.keepCount = 5,
    this.hasPassphrase = false,
    this.lastRunIso,
  });

  final bool enabled;
  final String directoryPath;
  final int keepCount;
  final bool hasPassphrase;
  final String? lastRunIso;
}

class AutoBackupService {
  AutoBackupService({
    required this.db,
    required this.secretStore,
    EncryptedBackupCodec? encryptedCodec,
  }) : _codec = encryptedCodec ?? const EncryptedBackupCodec();

  static const _kEnabled = 'auto_backup_enabled';
  static const _kDir = 'auto_backup_dir';
  static const _kKeepCount = 'auto_backup_keep_count';
  static const _kLastRun = 'auto_backup_last_run';
  static const _kSecretPassphrase = 'mind_toolkit_auto_backup_passphrase';
  static const _autoPrefix = 'mind_toolkit_auto_';

  final AppDatabase db;
  final KeyValueSecretStore secretStore;
  final EncryptedBackupCodec _codec;

  Future<String?> _readPassphrase() async {
    try {
      final value = await secretStore.read(_kSecretPassphrase);
      return (value != null && value.isNotEmpty) ? value : null;
    } catch (_) {
      return null;
    }
  }

  Future<AutoBackupConfig> loadConfig() async {
    final enabled = (await db.getMeta(_kEnabled)) == 'true';
    final dir = await db.getMeta(_kDir) ?? '';
    final keepRaw = await db.getMeta(_kKeepCount);
    final keepCount = (int.tryParse(keepRaw ?? '') ?? 5).clamp(1, 50);
    final lastRun = await db.getMeta(_kLastRun);
    final passphrase = await _readPassphrase();

    return AutoBackupConfig(
      enabled: enabled,
      directoryPath: dir,
      keepCount: keepCount,
      hasPassphrase: passphrase != null,
      lastRunIso: lastRun,
    );
  }

  Future<void> saveConfig({
    required bool enabled,
    required String directoryPath,
    required int keepCount,
    String? passphrase,
    bool clearPassphrase = false,
  }) async {
    await db.setMeta(_kEnabled, enabled ? 'true' : 'false');
    await db.setMeta(_kDir, directoryPath.trim());
    await db.setMeta(_kKeepCount, keepCount.clamp(1, 50).toString());

    if (clearPassphrase) {
      try {
        await secretStore.delete(_kSecretPassphrase);
      } catch (_) {}
    } else if (passphrase != null && passphrase.isNotEmpty) {
      try {
        await secretStore.write(_kSecretPassphrase, passphrase);
      } catch (_) {}
    }
  }

  /// Writes a timestamped rolling auto-backup to [targetDir] and retains only
  /// the newest [keepCount] auto-backup files.
  Future<File> runAutoBackup({
    required Directory targetDir,
    required int keepCount,
    String? passphrase,
    DateTime? timestamp,
  }) async {
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }

    final backupService = BackupService(db, encryptedCodec: _codec);
    final plainJson = await backupService.buildBackupJsonString();
    final now = (timestamp ?? DateTime.now()).toUtc();
    final stamp = '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}_'
        '${now.millisecond.toString().padLeft(3, '0')}';

    final useEncrypted = passphrase != null && passphrase.isNotEmpty;
    final ext = useEncrypted ? 'mtbackup' : 'json';
    final content =
        useEncrypted ? await _codec.encrypt(plainJson, passphrase) : plainJson;

    final outFile = File(p.join(targetDir.path, '$_autoPrefix$stamp.$ext'));
    await outFile.writeAsString(content, flush: true);

    // Prune older auto-backup files beyond keepCount.
    final clampedKeep = keepCount.clamp(1, 50);
    final candidates = targetDir
        .listSync()
        .whereType<File>()
        .where((f) {
          final name = p.basename(f.path);
          return name.startsWith(_autoPrefix) &&
              (name.endsWith('.mtbackup') || name.endsWith('.json'));
        })
        .toList()
      ..sort((a, b) => p.basename(b.path).compareTo(p.basename(a.path)));

    if (candidates.length > clampedKeep) {
      for (final stale in candidates.skip(clampedKeep)) {
        try {
          stale.deleteSync();
        } catch (_) {}
      }
    }

    await db.setMeta(_kLastRun, now.toIso8601String());
    return outFile;
  }

  /// Executes a rolling auto-backup if enabled, directory exists, and at least
  /// 24 hours have passed since the last run.
  Future<bool> runIfDue({DateTime? now}) async {
    final config = await loadConfig();
    if (!config.enabled || config.directoryPath.isEmpty) return false;

    final targetDir = Directory(config.directoryPath);
    if (!targetDir.existsSync()) return false;

    final current = (now ?? DateTime.now()).toUtc();
    if (config.lastRunIso != null) {
      final lastRun = DateTime.tryParse(config.lastRunIso!)?.toUtc();
      if (lastRun != null &&
          current.difference(lastRun) < const Duration(hours: 24)) {
        return false;
      }
    }

    final passphrase = await _readPassphrase();
    await runAutoBackup(
      targetDir: targetDir,
      keepCount: config.keepCount,
      passphrase: passphrase,
      timestamp: current,
    );
    return true;
  }
}
