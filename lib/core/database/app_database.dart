import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';

part 'app_database.g.dart';

class BackupImportSummary {
  const BackupImportSummary({
    required this.inserted,
    required this.updated,
    required this.skipped,
  });

  final int inserted;
  final int updated;
  final int skipped;

  int get totalApplied => inserted + updated;
}

@DriftDatabase(tables: [DiaryEntries, ThoughtRecords, SafetyPlanItems, AppMeta])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _ensureUuidIndexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await _migrateV1ToV2();
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'mind_toolkit_local');
  }

  Future<void> _ensureUuidIndexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_diary_entries_uuid ON diary_entries(uuid)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_thought_records_uuid ON thought_records(uuid)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_safety_plan_items_uuid ON safety_plan_items(uuid)',
    );
  }

  static int _epochMsFromSqlDate(Object? raw, int fallbackMs) {
    if (raw is int) {
      // Drift stores DateTime as seconds by default; convert seconds -> ms.
      return raw.abs() < 100000000000 ? raw * 1000 : raw;
    }
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return parsed.toUtc().millisecondsSinceEpoch;
    }
    return fallbackMs;
  }

  Future<void> _backfillTableV2(String table, {String? dateColumn}) async {
    await customStatement('ALTER TABLE $table ADD COLUMN uuid TEXT');
    await customStatement('ALTER TABLE $table ADD COLUMN updated_at INTEGER');

    final selectCols = dateColumn != null ? 'id, $dateColumn' : 'id';
    final rows = await customSelect('SELECT $selectCols FROM $table').get();
    final nowMs = currentUtcEpochMs();

    for (final row in rows) {
      final id = row.read<int>('id');
      final uuidVal = generateRecordUuid();
      final updatedAtMs = dateColumn != null
          ? _epochMsFromSqlDate(row.data[dateColumn], nowMs)
          : nowMs;
      await customUpdate(
        'UPDATE $table SET uuid = ?, updated_at = ? WHERE id = ?',
        variables: [
          Variable.withString(uuidVal),
          Variable.withInt(updatedAtMs),
          Variable.withInt(id),
        ],
      );
    }
  }

  Future<void> _migrateV1ToV2() async {
    await _backfillTableV2('diary_entries', dateColumn: 'entry_date');
    await _backfillTableV2('thought_records', dateColumn: 'created_at');
    await _backfillTableV2('safety_plan_items');
    await _ensureUuidIndexes();
  }

  // --- App Meta ---

  Future<String?> getMeta(String key) async {
    final row = await (select(appMeta)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setMeta(String key, String value) async {
    await into(appMeta).insertOnConflictUpdate(
      AppMetaCompanion(key: Value(key), value: Value(value)),
    );
  }

  Future<void> deleteMeta(String key) async {
    await (delete(appMeta)..where((t) => t.key.equals(key))).go();
  }

  // --- Diary Card Queries ---

  Stream<List<DiaryEntry>> watchRecentDiaryEntries({int days = 7}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return (select(diaryEntries)
          ..where((t) => t.entryDate.isBiggerOrEqualValue(cutoff))
          ..orderBy([(t) => OrderingTerm.asc(t.entryDate)]))
        .watch();
  }

  Stream<List<DiaryEntry>> watchAllDiaryEntries() {
    return (select(diaryEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.entryDate)]))
        .watch();
  }

  Future<List<DiaryEntry>> getAllDiaryEntries() => select(diaryEntries).get();

  Future<int> insertDiaryEntry(DiaryEntriesCompanion entry) =>
      into(diaryEntries).insert(entry);

  Future<int> deleteDiaryEntry(int id) =>
      (delete(diaryEntries)..where((t) => t.id.equals(id))).go();

  // --- Thought Record Queries ---

  Stream<List<ThoughtRecord>> watchAllThoughtRecords() {
    return (select(thoughtRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<List<ThoughtRecord>> getAllThoughtRecords() =>
      select(thoughtRecords).get();

  Future<int> insertThoughtRecord(ThoughtRecordsCompanion record) =>
      into(thoughtRecords).insert(record);

  Future<int> deleteThoughtRecord(int id) =>
      (delete(thoughtRecords)..where((t) => t.id.equals(id))).go();

  // --- Safety Plan Queries ---

  Stream<List<SafetyPlanItem>> watchAllSafetyPlanItems() {
    return (select(safetyPlanItems)
          ..orderBy([
            (t) => OrderingTerm.asc(t.category),
            (t) => OrderingTerm.asc(t.sortOrder),
          ]))
        .watch();
  }

  Future<List<SafetyPlanItem>> getAllSafetyPlanItems() =>
      select(safetyPlanItems).get();

  Future<int> upsertSafetyPlanItem(SafetyPlanItemsCompanion item) =>
      into(safetyPlanItems).insertOnConflictUpdate(item);

  Future<int> deleteSafetyPlanItem(int id) =>
      (delete(safetyPlanItems)..where((t) => t.id.equals(id))).go();

  // --- Bulk Import (used by JSON / encrypted restore) ---

  Future<void> importBackupData({
    required List<DiaryEntriesCompanion> diary,
    required List<ThoughtRecordsCompanion> thoughts,
    required List<SafetyPlanItemsCompanion> safetyPlan,
    bool replaceExisting = false,
  }) async {
    await transaction(() async {
      if (replaceExisting) {
        await delete(diaryEntries).go();
        await delete(thoughtRecords).go();
        await delete(safetyPlanItems).go();
      }
      await batch((b) {
        b.insertAll(diaryEntries, diary);
        b.insertAll(thoughtRecords, thoughts);
        b.insertAll(safetyPlanItems, safetyPlan);
      });
    });
  }

  /// Conflict-safe merge import: deduplicates by UUID and updates only when
  /// the incoming record has a strictly newer `updatedAt` UTC epoch.
  Future<BackupImportSummary> mergeBackupData({
    required List<DiaryEntriesCompanion> diary,
    required List<ThoughtRecordsCompanion> thoughts,
    required List<SafetyPlanItemsCompanion> safetyPlan,
  }) async {
    var inserted = 0;
    var updated = 0;
    var skipped = 0;

    await transaction(() async {
      for (final item in diary) {
        final itemUuid =
            item.uuid.present ? item.uuid.value : generateRecordUuid();
        final itemUpdatedAt =
            item.updatedAt.present ? item.updatedAt.value : currentUtcEpochMs();
        final normalized = item.copyWith(
          uuid: Value(itemUuid),
          updatedAt: Value(itemUpdatedAt),
        );

        final existing = await (select(diaryEntries)
              ..where((t) => t.uuid.equals(itemUuid)))
            .getSingleOrNull();
        if (existing == null) {
          await into(diaryEntries).insert(normalized);
          inserted++;
        } else if (itemUpdatedAt > existing.updatedAt) {
          await (update(diaryEntries)..where((t) => t.uuid.equals(itemUuid)))
              .write(normalized);
          updated++;
        } else {
          skipped++;
        }
      }

      for (final item in thoughts) {
        final itemUuid =
            item.uuid.present ? item.uuid.value : generateRecordUuid();
        final itemUpdatedAt =
            item.updatedAt.present ? item.updatedAt.value : currentUtcEpochMs();
        final normalized = item.copyWith(
          uuid: Value(itemUuid),
          updatedAt: Value(itemUpdatedAt),
        );

        final existing = await (select(thoughtRecords)
              ..where((t) => t.uuid.equals(itemUuid)))
            .getSingleOrNull();
        if (existing == null) {
          await into(thoughtRecords).insert(normalized);
          inserted++;
        } else if (itemUpdatedAt > existing.updatedAt) {
          await (update(thoughtRecords)..where((t) => t.uuid.equals(itemUuid)))
              .write(normalized);
          updated++;
        } else {
          skipped++;
        }
      }

      for (final item in safetyPlan) {
        final itemUuid =
            item.uuid.present ? item.uuid.value : generateRecordUuid();
        final itemUpdatedAt =
            item.updatedAt.present ? item.updatedAt.value : currentUtcEpochMs();
        final normalized = item.copyWith(
          uuid: Value(itemUuid),
          updatedAt: Value(itemUpdatedAt),
        );

        final existing = await (select(safetyPlanItems)
              ..where((t) => t.uuid.equals(itemUuid)))
            .getSingleOrNull();
        if (existing == null) {
          await into(safetyPlanItems).insert(normalized);
          inserted++;
        } else if (itemUpdatedAt > existing.updatedAt) {
          await (update(safetyPlanItems)..where((t) => t.uuid.equals(itemUuid)))
              .write(normalized);
          updated++;
        } else {
          skipped++;
        }
      }
    });

    return BackupImportSummary(
      inserted: inserted,
      updated: updated,
      skipped: skipped,
    );
  }
}
