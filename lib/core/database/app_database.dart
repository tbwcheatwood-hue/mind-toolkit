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

@DriftDatabase(tables: [
  DiaryEntries,
  ThoughtRecords,
  SafetyPlanItems,
  AppMeta,
  SkillSessionLogs,
  DiaryCards,
  CustomSkills,
  PinnedSkills,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _ensureV2Indexes();
          await _ensureV3Indexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await _migrateV1ToV2();
          }
          if (from < 3) {
            await _migrateV2ToV3(m);
          }
          if (from < 4) {
            await _migrateV3ToV4(m);
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'mind_toolkit_local');
  }

  Future<void> _ensureV2Indexes() async {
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

  Future<void> _ensureV3Indexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_skill_session_logs_uuid ON skill_session_logs(uuid)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_diary_cards_uuid ON diary_cards(uuid)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_diary_cards_date ON diary_cards(card_date)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_custom_skills_uuid ON custom_skills(uuid)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_pinned_skills_uuid ON pinned_skills(uuid)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_pinned_skills_ref ON pinned_skills(skill_ref)',
    );
  }

  static int _epochMsFromSqlDate(Object? raw, int fallbackMs) {
    if (raw is int) {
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
    await _ensureV2Indexes();
  }

  Future<void> _migrateV2ToV3(Migrator m) async {
    await m.addColumn(thoughtRecords, thoughtRecords.sudsBefore);
    await m.addColumn(thoughtRecords, thoughtRecords.sudsAfter);
    await m.createTable(skillSessionLogs);
    await m.createTable(diaryCards);
    await m.createTable(customSkills);
    await m.createTable(pinnedSkills);
    await _ensureV3Indexes();
  }

  Future<void> _migrateV3ToV4(Migrator m) async {
    await m.addColumn(safetyPlanItems, safetyPlanItems.phone);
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

  // --- Diary Quick Check-In Queries ---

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

  Future<void> updateSafetyPlanItemById({
    required int id,
    required String category,
    required String title,
    String? details,
    String? phone,
    int? sortOrder,
  }) async {
    await (update(safetyPlanItems)..where((t) => t.id.equals(id))).write(
      SafetyPlanItemsCompanion(
        category: Value(category),
        title: Value(title),
        details: Value(details),
        phone: Value(phone),
        sortOrder: sortOrder != null ? Value(sortOrder) : const Value.absent(),
        updatedAt: Value(currentUtcEpochMs()),
      ),
    );
  }

  Future<int> deleteSafetyPlanItem(int id) =>
      (delete(safetyPlanItems)..where((t) => t.id.equals(id))).go();

  // --- Skill Session Log Queries ---

  Stream<List<SkillSessionLog>> watchAllSkillSessionLogs() {
    return (select(skillSessionLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .watch();
  }

  Future<List<SkillSessionLog>> getAllSkillSessionLogs() =>
      select(skillSessionLogs).get();

  Future<int> insertSkillSessionLog(SkillSessionLogsCompanion log) =>
      into(skillSessionLogs).insert(log);

  Future<int> deleteSkillSessionLog(int id) =>
      (delete(skillSessionLogs)..where((t) => t.id.equals(id))).go();

  // --- Structured DBT Diary Card Queries ---

  Stream<List<DiaryCard>> watchAllDiaryCards() {
    return (select(diaryCards)
          ..orderBy([(t) => OrderingTerm.desc(t.cardDate)]))
        .watch();
  }

  Future<List<DiaryCard>> getAllDiaryCards() => select(diaryCards).get();

  Future<DiaryCard?> getDiaryCardByDate(String cardDate) {
    return (select(diaryCards)..where((t) => t.cardDate.equals(cardDate)))
        .getSingleOrNull();
  }

  Future<int> upsertDiaryCardByDate(DiaryCardsCompanion card) async {
    final existing = await getDiaryCardByDate(card.cardDate.value);
    if (existing == null) {
      return into(diaryCards).insert(card);
    }
    final next = card.copyWith(
      id: Value(existing.id),
      uuid: Value(existing.uuid),
      updatedAt: Value(currentUtcEpochMs()),
    );
    await (update(diaryCards)..where((t) => t.id.equals(existing.id)))
        .write(next);
    return existing.id;
  }

  Future<int> deleteDiaryCard(int id) =>
      (delete(diaryCards)..where((t) => t.id.equals(id))).go();

  // --- Custom Skills Queries ---

  Stream<List<CustomSkill>> watchAllCustomSkills() {
    return (select(customSkills)
          ..orderBy([(t) => OrderingTerm.asc(t.title)]))
        .watch();
  }

  Future<List<CustomSkill>> getAllCustomSkills() => select(customSkills).get();

  Future<int> insertCustomSkill(CustomSkillsCompanion skill) =>
      into(customSkills).insert(skill);

  Future<void> updateCustomSkillById({
    required int id,
    required String title,
    required String category,
    required String summary,
    required String whenToUse,
    required List<String> steps,
  }) async {
    await (update(customSkills)..where((t) => t.id.equals(id))).write(
      CustomSkillsCompanion(
        title: Value(title),
        category: Value(category),
        summary: Value(summary),
        whenToUse: Value(whenToUse),
        steps: Value(steps),
        updatedAt: Value(currentUtcEpochMs()),
      ),
    );
  }

  Future<int> deleteCustomSkill(int id) async {
    return transaction(() async {
      final row = await (select(customSkills)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row != null) {
        await (delete(pinnedSkills)..where((t) => t.skillRef.equals(row.uuid)))
            .go();
      }
      return (delete(customSkills)..where((t) => t.id.equals(id))).go();
    });
  }

  // --- Pinned Skills Queries ---

  Stream<List<PinnedSkill>> watchPinnedSkills() {
    return (select(pinnedSkills)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Future<List<PinnedSkill>> getAllPinnedSkills() => select(pinnedSkills).get();

  Future<bool> isSkillPinned(String skillRef) async {
    final row = await (select(pinnedSkills)
          ..where((t) => t.skillRef.equals(skillRef)))
        .getSingleOrNull();
    return row != null;
  }

  Future<bool> togglePinSkill(String skillRef) async {
    return transaction(() async {
      final existing = await (select(pinnedSkills)
            ..where((t) => t.skillRef.equals(skillRef)))
          .getSingleOrNull();
      if (existing != null) {
        await (delete(pinnedSkills)..where((t) => t.id.equals(existing.id)))
            .go();
        return false;
      }
      final existingAll = await getAllPinnedSkills();
      final nextOrder = existingAll.isEmpty
          ? 0
          : existingAll
                  .map((p) => p.sortOrder)
                  .reduce((a, b) => a > b ? a : b) +
              1;
      await into(pinnedSkills).insert(
        PinnedSkillsCompanion.insert(
          skillRef: skillRef,
          sortOrder: Value(nextOrder),
        ),
      );
      return true;
    });
  }

  // --- Bulk Import (used by JSON / encrypted restore) ---

  Future<void> importBackupData({
    required List<DiaryEntriesCompanion> diary,
    required List<ThoughtRecordsCompanion> thoughts,
    required List<SafetyPlanItemsCompanion> safetyPlan,
    List<SkillSessionLogsCompanion> skillSessionLogsList = const [],
    List<DiaryCardsCompanion> diaryCardsList = const [],
    List<CustomSkillsCompanion> customSkillsList = const [],
    List<PinnedSkillsCompanion> pinnedSkillsList = const [],
    bool replaceExisting = false,
  }) async {
    await transaction(() async {
      if (replaceExisting) {
        await delete(diaryEntries).go();
        await delete(thoughtRecords).go();
        await delete(safetyPlanItems).go();
        await delete(skillSessionLogs).go();
        await delete(diaryCards).go();
        await delete(customSkills).go();
        await delete(pinnedSkills).go();
      }
      await batch((b) {
        b.insertAll(diaryEntries, diary);
        b.insertAll(thoughtRecords, thoughts);
        b.insertAll(safetyPlanItems, safetyPlan);
        b.insertAll(skillSessionLogs, skillSessionLogsList);
        b.insertAll(diaryCards, diaryCardsList);
        b.insertAll(customSkills, customSkillsList);
        b.insertAll(pinnedSkills, pinnedSkillsList);
      });
    });
  }

  /// Conflict-safe merge import: deduplicates by UUID (or natural unique key
  /// on `diary_cards.card_date` / `pinned_skills.skill_ref`) and updates only
  /// when the incoming record has a strictly newer `updatedAt` UTC epoch.
  Future<BackupImportSummary> mergeBackupData({
    required List<DiaryEntriesCompanion> diary,
    required List<ThoughtRecordsCompanion> thoughts,
    required List<SafetyPlanItemsCompanion> safetyPlan,
    List<SkillSessionLogsCompanion> skillSessionLogsList = const [],
    List<DiaryCardsCompanion> diaryCardsList = const [],
    List<CustomSkillsCompanion> customSkillsList = const [],
    List<PinnedSkillsCompanion> pinnedSkillsList = const [],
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

      for (final item in skillSessionLogsList) {
        final itemUuid =
            item.uuid.present ? item.uuid.value : generateRecordUuid();
        final itemUpdatedAt =
            item.updatedAt.present ? item.updatedAt.value : currentUtcEpochMs();
        final normalized = item.copyWith(
          uuid: Value(itemUuid),
          updatedAt: Value(itemUpdatedAt),
        );

        final existing = await (select(skillSessionLogs)
              ..where((t) => t.uuid.equals(itemUuid)))
            .getSingleOrNull();
        if (existing == null) {
          await into(skillSessionLogs).insert(normalized);
          inserted++;
        } else if (itemUpdatedAt > existing.updatedAt) {
          await (update(skillSessionLogs)
                ..where((t) => t.uuid.equals(itemUuid)))
              .write(normalized);
          updated++;
        } else {
          skipped++;
        }
      }

      for (final item in diaryCardsList) {
        final itemUuid =
            item.uuid.present ? item.uuid.value : generateRecordUuid();
        final itemUpdatedAt =
            item.updatedAt.present ? item.updatedAt.value : currentUtcEpochMs();
        final normalized = item.copyWith(
          uuid: Value(itemUuid),
          updatedAt: Value(itemUpdatedAt),
        );

        final existing = await (select(diaryCards)
              ..where(
                (t) =>
                    t.uuid.equals(itemUuid) |
                    t.cardDate.equals(item.cardDate.value),
              ))
            .getSingleOrNull();
        if (existing == null) {
          await into(diaryCards).insert(normalized);
          inserted++;
        } else if (itemUpdatedAt > existing.updatedAt) {
          await (update(diaryCards)..where((t) => t.id.equals(existing.id)))
              .write(normalized.copyWith(uuid: Value(existing.uuid)));
          updated++;
        } else {
          skipped++;
        }
      }

      for (final item in customSkillsList) {
        final itemUuid =
            item.uuid.present ? item.uuid.value : generateRecordUuid();
        final itemUpdatedAt =
            item.updatedAt.present ? item.updatedAt.value : currentUtcEpochMs();
        final normalized = item.copyWith(
          uuid: Value(itemUuid),
          updatedAt: Value(itemUpdatedAt),
        );

        final existing = await (select(customSkills)
              ..where((t) => t.uuid.equals(itemUuid)))
            .getSingleOrNull();
        if (existing == null) {
          await into(customSkills).insert(normalized);
          inserted++;
        } else if (itemUpdatedAt > existing.updatedAt) {
          await (update(customSkills)..where((t) => t.uuid.equals(itemUuid)))
              .write(normalized);
          updated++;
        } else {
          skipped++;
        }
      }

      for (final item in pinnedSkillsList) {
        final itemUuid =
            item.uuid.present ? item.uuid.value : generateRecordUuid();
        final itemUpdatedAt =
            item.updatedAt.present ? item.updatedAt.value : currentUtcEpochMs();
        final normalized = item.copyWith(
          uuid: Value(itemUuid),
          updatedAt: Value(itemUpdatedAt),
        );

        final existing = await (select(pinnedSkills)
              ..where(
                (t) =>
                    t.uuid.equals(itemUuid) |
                    t.skillRef.equals(item.skillRef.value),
              ))
            .getSingleOrNull();
        if (existing == null) {
          await into(pinnedSkills).insert(normalized);
          inserted++;
        } else if (itemUpdatedAt > existing.updatedAt) {
          await (update(pinnedSkills)..where((t) => t.id.equals(existing.id)))
              .write(normalized.copyWith(uuid: Value(existing.uuid)));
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
