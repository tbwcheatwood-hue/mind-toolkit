import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [DiaryEntries, ThoughtRecords, SafetyPlanItems, AppMeta])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'mind_toolkit_local');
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

  // --- Bulk Import (used by JSON restore) ---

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
}
