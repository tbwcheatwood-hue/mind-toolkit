import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

const _uuidGenerator = Uuid();

String generateRecordUuid() => _uuidGenerator.v4();

int currentUtcEpochMs() => DateTime.now().toUtc().millisecondsSinceEpoch;

/// Converts a Dart `List<String>` to/from a JSON string in SQLite.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    if (fromDb.isEmpty) return [];
    final decoded = jsonDecode(fromDb) as List<dynamic>;
    return decoded.map((e) => e.toString()).toList();
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// 1. DBT 30-Second Quick Check-In
class DiaryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().clientDefault(generateRecordUuid)();
  IntColumn get updatedAt => integer().clientDefault(currentUtcEpochMs)();
  DateTimeColumn get entryDate => dateTime().withDefault(currentDateAndTime)();

  // Core emotion sliders (0 to 5 scale)
  IntColumn get anxiety => integer().withDefault(const Constant(0))();
  IntColumn get anger => integer().withDefault(const Constant(0))();
  IntColumn get sadness => integer().withDefault(const Constant(0))();
  IntColumn get calm => integer().withDefault(const Constant(0))();

  // JSON list of skill names used that day
  TextColumn get skillsUsed => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();

  TextColumn get notes => text().nullable()();
}

/// 2. CBT 4-Step Thought Reframer
class ThoughtRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().clientDefault(generateRecordUuid)();
  IntColumn get updatedAt => integer().clientDefault(currentUtcEpochMs)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  TextColumn get triggerSituation => text()();
  TextColumn get automaticThought => text()();

  // JSON list of selected cognitive distortions
  TextColumn get distortions => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();

  TextColumn get balancedAlternative => text()();

  // Legacy 0-100 distress rating before & after reframing
  IntColumn get intensityBefore => integer().nullable()();
  IntColumn get intensityAfter => integer().nullable()();

  // Optional 0-10 SUDS distress rating before & after reframing
  IntColumn get sudsBefore => integer().nullable()();
  IntColumn get sudsAfter => integer().nullable()();
}

/// 3. Customizable SOS / Crisis Safety Plan
class SafetyPlanItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().clientDefault(generateRecordUuid)();
  IntColumn get updatedAt => integer().clientDefault(currentUtcEpochMs)();

  // Category: 'warning_sign', 'coping_strategy', 'distraction', 'contact', 'crisis_resource' (plus legacy 'safe_place')
  TextColumn get category => text()();
  TextColumn get title => text()();
  TextColumn get details => text().nullable()();
  TextColumn get phone => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// 4. Local key-value store for app preferences (e.g., disclaimer acceptance)
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// 5. SUDS pre/post session logs for SOS & Library skill runs
class SkillSessionLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().clientDefault(generateRecordUuid)();
  IntColumn get updatedAt => integer().clientDefault(currentUtcEpochMs)();
  DateTimeColumn get completedAt =>
      dateTime().withDefault(currentDateAndTime)();

  TextColumn get skillId => text()();
  TextColumn get skillTitle => text()();
  TextColumn get source => text()(); // 'sos', 'library', 'reframer'

  IntColumn get sudsBefore => integer().nullable()();
  IntColumn get sudsAfter => integer().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

/// 6. Structured Daily DBT Diary Card (one editable entry per YYYY-MM-DD day)
class DiaryCards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().clientDefault(generateRecordUuid)();
  IntColumn get updatedAt => integer().clientDefault(currentUtcEpochMs)();

  TextColumn get cardDate => text()(); // YYYY-MM-DD
  RealColumn get sleepHours => real().withDefault(const Constant(7.0))();

  // Emotion intensities (0-5)
  IntColumn get anxiety => integer().withDefault(const Constant(0))();
  IntColumn get anger => integer().withDefault(const Constant(0))();
  IntColumn get sadness => integer().withDefault(const Constant(0))();
  IntColumn get shame => integer().withDefault(const Constant(0))();
  IntColumn get joy => integer().withDefault(const Constant(0))();

  // Target urges (0-5)
  IntColumn get urgeWithdraw => integer().withDefault(const Constant(0))();
  IntColumn get urgeAvoid => integer().withDefault(const Constant(0))();
  IntColumn get urgeRuminate => integer().withDefault(const Constant(0))();
  IntColumn get urgeSnap => integer().withDefault(const Constant(0))();

  TextColumn get skillsPracticed => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();
  TextColumn get notes => text().nullable()();
}

/// 7. User-authored coping skills cards
class CustomSkills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().clientDefault(generateRecordUuid)();
  IntColumn get updatedAt => integer().clientDefault(currentUtcEpochMs)();

  TextColumn get title => text()();
  TextColumn get category => text()();
  TextColumn get summary => text()();
  TextColumn get whenToUse => text().withDefault(const Constant(''))();
  TextColumn get steps => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();
}

/// 8. Pinned skills (references bundled JSON skill ID or custom skill UUID)
class PinnedSkills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().clientDefault(generateRecordUuid)();
  IntColumn get updatedAt => integer().clientDefault(currentUtcEpochMs)();

  TextColumn get skillRef => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}
