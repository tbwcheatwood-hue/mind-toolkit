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

  /// Serializes all SQLite tables into a single portable JSON string (`schemaVersion: 3`).
  Future<String> buildBackupJsonString() async {
    final diary = await db.getAllDiaryEntries();
    final thoughts = await db.getAllThoughtRecords();
    final safety = await db.getAllSafetyPlanItems();
    final skillLogs = await db.getAllSkillSessionLogs();
    final diaryCards = await db.getAllDiaryCards();
    final customSkills = await db.getAllCustomSkills();
    final pinnedSkills = await db.getAllPinnedSkills();

    final payload = {
      'app': 'mind_toolkit',
      'schemaVersion': 4,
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
                'sudsBefore': t.sudsBefore,
                'sudsAfter': t.sudsAfter,
              })
          .toList(),
      'safetyPlanItems': safety
          .map((s) => {
                'uuid': s.uuid,
                'updatedAt': s.updatedAt,
                'category': s.category,
                'title': s.title,
                'details': s.details,
                'phone': s.phone,
                'sortOrder': s.sortOrder,
              })
          .toList(),
      'skillSessionLogs': skillLogs
          .map((l) => {
                'uuid': l.uuid,
                'updatedAt': l.updatedAt,
                'completedAt': l.completedAt.toIso8601String(),
                'skillId': l.skillId,
                'skillTitle': l.skillTitle,
                'source': l.source,
                'sudsBefore': l.sudsBefore,
                'sudsAfter': l.sudsAfter,
                'durationSeconds': l.durationSeconds,
                'notes': l.notes,
              })
          .toList(),
      'diaryCards': diaryCards
          .map((c) => {
                'uuid': c.uuid,
                'updatedAt': c.updatedAt,
                'cardDate': c.cardDate,
                'sleepHours': c.sleepHours,
                'anxiety': c.anxiety,
                'anger': c.anger,
                'sadness': c.sadness,
                'shame': c.shame,
                'joy': c.joy,
                'urgeWithdraw': c.urgeWithdraw,
                'urgeAvoid': c.urgeAvoid,
                'urgeRuminate': c.urgeRuminate,
                'urgeSnap': c.urgeSnap,
                'skillsPracticed': c.skillsPracticed,
                'notes': c.notes,
              })
          .toList(),
      'customSkills': customSkills
          .map((s) => {
                'uuid': s.uuid,
                'updatedAt': s.updatedAt,
                'title': s.title,
                'category': s.category,
                'summary': s.summary,
                'whenToUse': s.whenToUse,
                'steps': s.steps,
              })
          .toList(),
      'pinnedSkills': pinnedSkills
          .map((p) => {
                'uuid': p.uuid,
                'updatedAt': p.updatedAt,
                'skillRef': p.skillRef,
                'sortOrder': p.sortOrder,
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

  static String _resolveUuid(Object? raw) {
    final s = (raw as String?)?.trim();
    return (s == null || s.isEmpty) ? generateRecordUuid() : s;
  }

  ({
    List<DiaryEntriesCompanion> diary,
    List<ThoughtRecordsCompanion> thoughts,
    List<SafetyPlanItemsCompanion> safetyPlan,
    List<SkillSessionLogsCompanion> skillLogs,
    List<DiaryCardsCompanion> diaryCards,
    List<CustomSkillsCompanion> customSkills,
    List<PinnedSkillsCompanion> pinnedSkills,
  }) _parseCompanions(String rawString) {
    final decoded = jsonDecode(rawString);
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'mind_toolkit') {
      throw const FormatException('Not a valid Mind Toolkit backup file.');
    }

    final diaryRaw = (decoded['diaryEntries'] as List<dynamic>? ?? []);
    final thoughtsRaw = (decoded['thoughtRecords'] as List<dynamic>? ?? []);
    final safetyRaw = (decoded['safetyPlanItems'] as List<dynamic>? ?? []);
    final skillLogsRaw = (decoded['skillSessionLogs'] as List<dynamic>? ?? []);
    final diaryCardsRaw = (decoded['diaryCards'] as List<dynamic>? ?? []);
    final customSkillsRaw = (decoded['customSkills'] as List<dynamic>? ?? []);
    final pinnedSkillsRaw = (decoded['pinnedSkills'] as List<dynamic>? ?? []);
    final nowMs = currentUtcEpochMs();

    final diaryCompanions = diaryRaw.map((e) {
      final m = e as Map<String, dynamic>;
      final entryDate = DateTime.parse(m['entryDate'] as String);
      return DiaryEntriesCompanion.insert(
        uuid: Value(_resolveUuid(m['uuid'])),
        updatedAt: Value(
          (m['updatedAt'] as num?)?.toInt() ??
              entryDate.toUtc().millisecondsSinceEpoch,
        ),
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
      return ThoughtRecordsCompanion.insert(
        uuid: Value(_resolveUuid(m['uuid'])),
        updatedAt: Value(
          (m['updatedAt'] as num?)?.toInt() ??
              createdAt.toUtc().millisecondsSinceEpoch,
        ),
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
        sudsBefore: Value((m['sudsBefore'] as num?)?.toInt()),
        sudsAfter: Value((m['sudsAfter'] as num?)?.toInt()),
      );
    }).toList();

    final safetyCompanions = safetyRaw.map((s) {
      final m = s as Map<String, dynamic>;
      return SafetyPlanItemsCompanion.insert(
        uuid: Value(_resolveUuid(m['uuid'])),
        updatedAt: Value((m['updatedAt'] as num?)?.toInt() ?? nowMs),
        category: m['category'] as String,
        title: m['title'] as String,
        details: Value(m['details'] as String?),
        phone: Value(m['phone'] as String?),
        sortOrder: Value((m['sortOrder'] as num?)?.toInt() ?? 0),
      );
    }).toList();

    final skillLogCompanions = skillLogsRaw.map((l) {
      final m = l as Map<String, dynamic>;
      final completedAt = DateTime.parse(m['completedAt'] as String);
      return SkillSessionLogsCompanion.insert(
        uuid: Value(_resolveUuid(m['uuid'])),
        updatedAt: Value(
          (m['updatedAt'] as num?)?.toInt() ??
              completedAt.toUtc().millisecondsSinceEpoch,
        ),
        completedAt: Value(completedAt),
        skillId: m['skillId'] as String,
        skillTitle: m['skillTitle'] as String,
        source: m['source'] as String,
        sudsBefore: Value((m['sudsBefore'] as num?)?.toInt()),
        sudsAfter: Value((m['sudsAfter'] as num?)?.toInt()),
        durationSeconds: Value((m['durationSeconds'] as num?)?.toInt()),
        notes: Value(m['notes'] as String?),
      );
    }).toList();

    final diaryCardCompanions = diaryCardsRaw.map((c) {
      final m = c as Map<String, dynamic>;
      return DiaryCardsCompanion.insert(
        uuid: Value(_resolveUuid(m['uuid'])),
        updatedAt: Value((m['updatedAt'] as num?)?.toInt() ?? nowMs),
        cardDate: m['cardDate'] as String,
        sleepHours: Value((m['sleepHours'] as num?)?.toDouble() ?? 7.0),
        anxiety: Value((m['anxiety'] as num?)?.toInt() ?? 0),
        anger: Value((m['anger'] as num?)?.toInt() ?? 0),
        sadness: Value((m['sadness'] as num?)?.toInt() ?? 0),
        shame: Value((m['shame'] as num?)?.toInt() ?? 0),
        joy: Value((m['joy'] as num?)?.toInt() ?? 0),
        urgeWithdraw: Value((m['urgeWithdraw'] as num?)?.toInt() ?? 0),
        urgeAvoid: Value((m['urgeAvoid'] as num?)?.toInt() ?? 0),
        urgeRuminate: Value((m['urgeRuminate'] as num?)?.toInt() ?? 0),
        urgeSnap: Value((m['urgeSnap'] as num?)?.toInt() ?? 0),
        skillsPracticed: Value(
          (m['skillsPracticed'] as List<dynamic>? ?? [])
              .map((s) => s.toString())
              .toList(),
        ),
        notes: Value(m['notes'] as String?),
      );
    }).toList();

    final customSkillCompanions = customSkillsRaw.map((s) {
      final m = s as Map<String, dynamic>;
      return CustomSkillsCompanion.insert(
        uuid: Value(_resolveUuid(m['uuid'])),
        updatedAt: Value((m['updatedAt'] as num?)?.toInt() ?? nowMs),
        title: m['title'] as String,
        category: m['category'] as String,
        summary: m['summary'] as String,
        whenToUse: Value((m['whenToUse'] as String?) ?? ''),
        steps: Value(
          (m['steps'] as List<dynamic>? ?? [])
              .map((step) => step.toString())
              .toList(),
        ),
      );
    }).toList();

    final pinnedSkillCompanions = pinnedSkillsRaw.map((p) {
      final m = p as Map<String, dynamic>;
      return PinnedSkillsCompanion.insert(
        uuid: Value(_resolveUuid(m['uuid'])),
        updatedAt: Value((m['updatedAt'] as num?)?.toInt() ?? nowMs),
        skillRef: m['skillRef'] as String,
        sortOrder: Value((m['sortOrder'] as num?)?.toInt() ?? 0),
      );
    }).toList();

    return (
      diary: diaryCompanions,
      thoughts: thoughtCompanions,
      safetyPlan: safetyCompanions,
      skillLogs: skillLogCompanions,
      diaryCards: diaryCardCompanions,
      customSkills: customSkillCompanions,
      pinnedSkills: pinnedSkillCompanions,
    );
  }

  /// Conflict-safe merge import from a JSON backup string.
  Future<BackupImportSummary> mergeFromJsonString(String rawString) async {
    final parsed = _parseCompanions(rawString);
    return db.mergeBackupData(
      diary: parsed.diary,
      thoughts: parsed.thoughts,
      safetyPlan: parsed.safetyPlan,
      skillSessionLogsList: parsed.skillLogs,
      diaryCardsList: parsed.diaryCards,
      customSkillsList: parsed.customSkills,
      pinnedSkillsList: parsed.pinnedSkills,
    );
  }

  /// Parses and imports records from a JSON backup string.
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
        skillSessionLogsList: parsed.skillLogs,
        diaryCardsList: parsed.diaryCards,
        customSkillsList: parsed.customSkills,
        pinnedSkillsList: parsed.pinnedSkills,
        replaceExisting: true,
      );
      return parsed.diary.length +
          parsed.thoughts.length +
          parsed.safetyPlan.length +
          parsed.skillLogs.length +
          parsed.diaryCards.length +
          parsed.customSkills.length +
          parsed.pinnedSkills.length;
    }

    final summary = await db.mergeBackupData(
      diary: parsed.diary,
      thoughts: parsed.thoughts,
      safetyPlan: parsed.safetyPlan,
      skillSessionLogsList: parsed.skillLogs,
      diaryCardsList: parsed.diaryCards,
      customSkillsList: parsed.customSkills,
      pinnedSkillsList: parsed.pinnedSkills,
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
        skillSessionLogsList: parsed.skillLogs,
        diaryCardsList: parsed.diaryCards,
        customSkillsList: parsed.customSkills,
        pinnedSkillsList: parsed.pinnedSkills,
        replaceExisting: true,
      );
      final total = parsed.diary.length +
          parsed.thoughts.length +
          parsed.safetyPlan.length +
          parsed.skillLogs.length +
          parsed.diaryCards.length +
          parsed.customSkills.length +
          parsed.pinnedSkills.length;
      return BackupImportSummary(inserted: total, updated: 0, skipped: 0);
    }

    return mergeFromJsonString(rawString);
  }

  Future<int?> importFromJson({bool replaceExisting = false}) async {
    final summary = await importBackupFile(replaceExisting: replaceExisting);
    return summary?.totalApplied;
  }
}
