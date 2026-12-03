import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import '../database/app_database.dart';

class BackupService {
  BackupService(this.db);

  final AppDatabase db;

  /// Serializes all SQLite tables into a single portable JSON string.
  Future<String> buildBackupJsonString() async {
    final diary = await db.getAllDiaryEntries();
    final thoughts = await db.getAllThoughtRecords();
    final safety = await db.getAllSafetyPlanItems();

    final payload = {
      'app': 'mind_toolkit',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'diaryEntries': diary
          .map((e) => {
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
                'category': s.category,
                'title': s.title,
                'details': s.details,
                'sortOrder': s.sortOrder,
              })
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Exports all SQLite tables into a single portable JSON file.
  /// Returns true if saved, false if the user canceled.
  Future<bool> exportToJson() async {
    final jsonString = await buildBackupJsonString();
    final bytes = Uint8List.fromList(utf8.encode(jsonString));
    final dateTag = DateTime.now().toIso8601String().split('T').first;

    final Uri? savedUri = await FilePicker.saveFile(
      dialogTitle: 'Export Mind Toolkit Backup',
      fileName: 'mind_toolkit_backup_$dateTag.json',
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

  /// Parses and imports records from a JSON backup string.
  /// Returns the total number of imported records.
  Future<int> importFromJsonString(
    String rawString, {
    bool replaceExisting = false,
  }) async {
    final decoded = jsonDecode(rawString);
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'mind_toolkit') {
      throw const FormatException('Not a valid Mind Toolkit backup file.');
    }

    final diaryRaw = (decoded['diaryEntries'] as List<dynamic>? ?? []);
    final thoughtsRaw = (decoded['thoughtRecords'] as List<dynamic>? ?? []);
    final safetyRaw = (decoded['safetyPlanItems'] as List<dynamic>? ?? []);

    final diaryCompanions = diaryRaw.map((e) {
      final m = e as Map<String, dynamic>;
      return DiaryEntriesCompanion.insert(
        entryDate: Value(DateTime.parse(m['entryDate'] as String)),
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
      return ThoughtRecordsCompanion.insert(
        createdAt: Value(DateTime.parse(m['createdAt'] as String)),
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
      return SafetyPlanItemsCompanion.insert(
        category: m['category'] as String,
        title: m['title'] as String,
        details: Value(m['details'] as String?),
        sortOrder: Value((m['sortOrder'] as num?)?.toInt() ?? 0),
      );
    }).toList();

    await db.importBackupData(
      diary: diaryCompanions,
      thoughts: thoughtCompanions,
      safetyPlan: safetyCompanions,
      replaceExisting: replaceExisting,
    );

    return diaryCompanions.length +
        thoughtCompanions.length +
        safetyCompanions.length;
  }

  /// Imports records from a previously exported JSON backup.
  /// Returns the total number of imported records, or null if canceled.
  Future<int?> importFromJson({bool replaceExisting = false}) async {
    final PlatformFile? picked = await FilePicker.pickFile(
      dialogTitle: 'Import Mind Toolkit Backup',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (picked == null) return null;

    final rawString = utf8.decode(await picked.readAsBytes());
    return importFromJsonString(rawString, replaceExisting: replaceExisting);
  }
}
