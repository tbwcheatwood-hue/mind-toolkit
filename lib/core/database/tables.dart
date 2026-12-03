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

/// 1. DBT 30-Second Diary Card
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

  // Optional 0-100 distress rating before & after reframing
  IntColumn get intensityBefore => integer().nullable()();
  IntColumn get intensityAfter => integer().nullable()();
}

/// 3. Customizable SOS / Crisis Safety Plan
class SafetyPlanItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().clientDefault(generateRecordUuid)();
  IntColumn get updatedAt => integer().clientDefault(currentUtcEpochMs)();

  // Category: 'warning_sign', 'coping_strategy', 'contact', 'safe_place'
  TextColumn get category => text()();
  TextColumn get title => text()();
  TextColumn get details => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// 4. Local key-value store for app preferences (e.g., disclaimer acceptance)
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
