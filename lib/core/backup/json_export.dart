import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import '../database/app_database.dart';
import '../database/tables.dart';
import 'encrypted_backup.dart';

class BackupService {
  BackupService(
    this.db, {
    EncryptedBackupCodec? encryptedCodec,
  }) : _codec = encryptedCodec ?? const EncryptedBackupCodec();

  final AppDatabase db;
  final EncryptedBackupCodec _codec;

  /// Serializes all SQLite tables into a single portable JSON string (`schemaVersion: 2`).
  Future<String> buildBackupJsonString() async {
    final diary = await db.getAllDiaryEntries();
    final thoughts = await db.getAllThoughtRecords();
    final safety = await db.getAllSafetyPlanItems();

    final payload = {
      'app': 'mind_toolkit',
      'schemaVersion': 2,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'diaryEntries': diary
          .map((e) => {
                'uuid': e.uuid,
                'updatedAt': e.updatedAt,
                'entryDate': e.entryDate.toIso8601String(),
                'anxiety': e.anxiety,
                'anger': e.anger,
                'sadness': e.sadness,
                'calm': e.calm,
                'skillsUsed': e.skillsUsed,
                'notes': e.notes,
              })
          .toList(),
      'thoughtRecords': thoughts
          .map((t) => {
                'uuid': t.uuid,
                'updatedAt': t.updatedAt,
                'createdAt': t.createdAt.toIso8601String(),
                'triggerSituation': t.triggerSituation,
                'automaticThought': t.automaticThought,
                'distortions': t.distortions,
                'balancedAlternative': t.balancedAlternative,
                'intensityBefore': t.intensityBefore,
                'intensityAfter': t.intensityAfter,
              })
          .toList(),
      'safetyPlanItems': safety
          .map((s) => {
                'uuid': s.uuid,
                'updatedAt': s.updatedAt,
                'category': s.category,
                'title': s.title,
                'details': s.details,
                'sortOrder': s.sortOrder,
              })
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<bool> _saveBytesToPicker({
    required String dialogTitle,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final Uri? savedUri = await FilePicker.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: bytes,
    );

    if (savedUri == null) return false;

    // On desktop platforms, saveFile may return a path without writing bytes.
    if (savedUri.scheme == 'file' || savedUri.scheme.isEmpty) {
      final path = savedUri.toFilePath();
      final file = File(path);
      if (!await file.exists() || await file.length() == 0) {
        await file.writeAsBytes(bytes);
      }
    }

    return true;
  }

  /// Exports a passphrase-encrypted `.mtbackup` file (AES-256-GCM + PBKDF2).
  Future<bool> exportEncryptedBackup(String passphrase) async {
    final jsonString = await buildBackupJsonString();
    final encrypted = await _codec.encrypt(jsonString, passphrase);
    final bytes = Uint8List.fromList(utf8.encode(encrypted));
    final dateTag = DateTime.now().toIso8601String().split('T').first;

    return _saveBytesToPicker(
      dialogTitle: 'Export Encrypted Mind Toolkit Backup',
      fileName: 'mind_toolkit_backup_$dateTag.mtbackup',
      bytes: bytes,
    );
  }

  /// Exports all SQLite tables into an unencrypted plain JSON file.
  /// Returns true if saved, false if the user canceled.
  Future<bool> exportToJson() async {
    final jsonString = await buildBackupJsonString();
    final bytes = Uint8List.fromList(utf8.encode(jsonString));
    final dateTag = DateTime.now().toIso8601String().split('T').first;

    return _saveBytesToPicker(
      dialogTitle: 'Export Mind Toolkit Plain JSON Backup',
      fileName: 'mind_toolkit_backup_$dateTag.json',
      bytes: bytes,
    );
  }

  ({
    List<DiaryEntriesCompanion> diary,
    List<ThoughtRecordsCompanion> thoughts,
    List<SafetyPlanItemsCompanion> safetyPlan,
  }) _parseCompanions(String rawString) {
    final decoded = jsonDecode(rawString);
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'mind_toolkit') {
      throw const FormatException('Not a valid Mind Toolkit backup file.');
    }

    final diaryRaw = (decoded['diaryEntries'] as List<dynamic>? ?? []);
    final thoughtsRaw = (decoded['thoughtRecords'] as List<dynamic>? ?? []);
    final safetyRaw = (decoded['safetyPlanItems'] as List<dynamic>? ?? []);
    final nowMs = currentUtcEpochMs();

    final diaryCompanions = diaryRaw.map((e) {
      final m = e as Map<String, dynamic>;
      final entryDate = DateTime.parse(m['entryDate'] as String);
      final uuid = (m['uuid'] as String?)?.trim();
      final updatedAt = (m['updatedAt'] as num?)?.toInt() ??
          entryDate.toUtc().millisecondsSinceEpoch;
      return DiaryEntriesCompanion.insert(
        uuid: Value(
          (uuid == null || uuid.isEmpty) ? generateRecordUuid() : uuid,
        ),
        updatedAt: Value(updatedAt),
        entryDate: Value(entryDate),
        anxiety: Value((m['anxiety'] as num?)?.toInt() ?? 0),
        anger: Value((m['anger'] as num?)?.toInt() ?? 0),
        sadness: Value((m['sadness'] as num?)?.toInt() ?? 0),
        calm: Value((m['calm'] as num?)?.toInt() ?? 0),
        skillsUsed: Value(
          (m['skillsUsed'] as List<dynamic>? ?? [])
              .map((s) => s.toString())
              .toList(),
        ),
        notes: Value(m['notes'] as String?),
      );
    }).toList();

    final thoughtCompanions = thoughtsRaw.map((t) {
      final m = t as Map<String, dynamic>;
      final createdAt = DateTime.parse(m['createdAt'] as String);
      final uuid = (m['uuid'] as String?)?.trim();
      final updatedAt = (m['updatedAt'] as num?)?.toInt() ??
          createdAt.toUtc().millisecondsSinceEpoch;
      return ThoughtRecordsCompanion.insert(
        uuid: Value(
          (uuid == null || uuid.isEmpty) ? generateRecordUuid() : uuid,
        ),
        updatedAt: Value(updatedAt),
        createdAt: Value(createdAt),
        triggerSituation: m['triggerSituation'] as String,
        automaticThought: m['automaticThought'] as String,
        distortions: Value(
          (m['distortions'] as List<dynamic>? ?? [])
              .map((d) => d.toString())
              .toList(),
        ),
        balancedAlternative: m['balancedAlternative'] as String,
        intensityBefore: Value((m['intensityBefore'] as num?)?.toInt()),
        intensityAfter: Value((m['intensityAfter'] as num?)?.toInt()),
      );
    }).toList();

    final safetyCompanions = safetyRaw.map((s) {
      final m = s as Map<String, dynamic>;
      final uuid = (m['uuid'] as String?)?.trim();
      final updatedAt = (m['updatedAt'] as num?)?.toInt() ?? nowMs;
      return SafetyPlanItemsCompanion.insert(
        uuid: Value(
          (uuid == null || uuid.isEmpty) ? generateRecordUuid() : uuid,
        ),
        updatedAt: Value(updatedAt),
        category: m['category'] as String,
        title: m['title'] as String,
        details: Value(m['details'] as String?),
        sortOrder: Value((m['sortOrder'] as num?)?.toInt() ?? 0),
      );
    }).toList();

    return (
      diary: diaryCompanions,
      thoughts: thoughtCompanions,
      safetyPlan: safetyCompanions,
    );
  }

  /// Conflict-safe merge import from a JSON backup string.
  /// Deduplicates by UUID and keeps the newest `updatedAt` record.
  Future<BackupImportSummary> mergeFromJsonString(String rawString) async {
    final parsed = _parseCompanions(rawString);
    return db.mergeBackupData(
      diary: parsed.diary,
      thoughts: parsed.thoughts,
      safetyPlan: parsed.safetyPlan,
    );
  }

  /// Parses and imports records from a JSON backup string.
  /// When [replaceExisting] is false, performs conflict-safe UUID merge.
  Future<int> importFromJsonString(
    String rawString, {
    bool replaceExisting = false,
  }) async {
    final parsed = _parseCompanions(rawString);
    if (replaceExisting) {
      await db.importBackupData(
        diary: parsed.diary,
        thoughts: parsed.thoughts,
        safetyPlan: parsed.safetyPlan,
        replaceExisting: true,
      );
      return parsed.diary.length +
          parsed.thoughts.length +
          parsed.safetyPlan.length;
    }

    final summary = await db.mergeBackupData(
      diary: parsed.diary,
      thoughts: parsed.thoughts,
      safetyPlan: parsed.safetyPlan,
    );
    return summary.totalApplied;
  }

  /// Picks either a `.mtbackup` encrypted archive or `.json` plain backup,
  /// decrypting if needed, and imports using merge or replace mode.
  Future<BackupImportSummary?> importBackupFile({
    required bool replaceExisting,
    Future<String?> Function()? onPassphraseNeeded,
  }) async {
    final PlatformFile? picked = await FilePicker.pickFile(
      dialogTitle: 'Import Mind Toolkit Backup',
      type: FileType.custom,
      allowedExtensions: ['mtbackup', 'json'],
    );

    if (picked == null) return null;

    var rawString = utf8.decode(await picked.readAsBytes());
    if (_codec.isEncryptedEnvelope(rawString)) {
      final passphrase = await onPassphraseNeeded?.call();
      if (passphrase == null || passphrase.isEmpty) {
        return null;
      }
      rawString = await _codec.decrypt(rawString, passphrase);
    }

    if (replaceExisting) {
      final parsed = _parseCompanions(rawString);
      await db.importBackupData(
        diary: parsed.diary,
        thoughts: parsed.thoughts,
        safetyPlan: parsed.safetyPlan,
        replaceExisting: true,
      );
      final total = parsed.diary.length +
          parsed.thoughts.length +
          parsed.safetyPlan.length;
      return BackupImportSummary(inserted: total, updated: 0, skipped: 0);
    }

    return mergeFromJsonString(rawString);
  }

  /// Backwards-compatible wrapper for plain JSON import.
  Future<int?> importFromJson({bool replaceExisting = false}) async {
    final summary = await importBackupFile(replaceExisting: replaceExisting);
    return summary?.totalApplied;
  }
}
