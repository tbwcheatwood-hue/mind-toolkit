// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DiaryEntriesTable extends DiaryEntries
    with TableInfo<$DiaryEntriesTable, DiaryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiaryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateRecordUuid,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: currentUtcEpochMs,
  );
  static const VerificationMeta _entryDateMeta = const VerificationMeta(
    'entryDate',
  );
  @override
  late final GeneratedColumn<DateTime> entryDate = GeneratedColumn<DateTime>(
    'entry_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _anxietyMeta = const VerificationMeta(
    'anxiety',
  );
  @override
  late final GeneratedColumn<int> anxiety = GeneratedColumn<int>(
    'anxiety',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _angerMeta = const VerificationMeta('anger');
  @override
  late final GeneratedColumn<int> anger = GeneratedColumn<int>(
    'anger',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sadnessMeta = const VerificationMeta(
    'sadness',
  );
  @override
  late final GeneratedColumn<int> sadness = GeneratedColumn<int>(
    'sadness',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _calmMeta = const VerificationMeta('calm');
  @override
  late final GeneratedColumn<int> calm = GeneratedColumn<int>(
    'calm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> skillsUsed =
      GeneratedColumn<String>(
        'skills_used',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($DiaryEntriesTable.$converterskillsUsed);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    updatedAt,
    entryDate,
    anxiety,
    anger,
    sadness,
    calm,
    skillsUsed,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diary_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiaryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('entry_date')) {
      context.handle(
        _entryDateMeta,
        entryDate.isAcceptableOrUnknown(data['entry_date']!, _entryDateMeta),
      );
    }
    if (data.containsKey('anxiety')) {
      context.handle(
        _anxietyMeta,
        anxiety.isAcceptableOrUnknown(data['anxiety']!, _anxietyMeta),
      );
    }
    if (data.containsKey('anger')) {
      context.handle(
        _angerMeta,
        anger.isAcceptableOrUnknown(data['anger']!, _angerMeta),
      );
    }
    if (data.containsKey('sadness')) {
      context.handle(
        _sadnessMeta,
        sadness.isAcceptableOrUnknown(data['sadness']!, _sadnessMeta),
      );
    }
    if (data.containsKey('calm')) {
      context.handle(
        _calmMeta,
        calm.isAcceptableOrUnknown(data['calm']!, _calmMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiaryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiaryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      entryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entry_date'],
      )!,
      anxiety: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anxiety'],
      )!,
      anger: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anger'],
      )!,
      sadness: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sadness'],
      )!,
      calm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calm'],
      )!,
      skillsUsed: $DiaryEntriesTable.$converterskillsUsed.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}skills_used'],
        )!,
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $DiaryEntriesTable createAlias(String alias) {
    return $DiaryEntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterskillsUsed =
      const StringListConverter();
}

class DiaryEntry extends DataClass implements Insertable<DiaryEntry> {
  final int id;
  final String uuid;
  final int updatedAt;
  final DateTime entryDate;
  final int anxiety;
  final int anger;
  final int sadness;
  final int calm;
  final List<String> skillsUsed;
  final String? notes;
  const DiaryEntry({
    required this.id,
    required this.uuid,
    required this.updatedAt,
    required this.entryDate,
    required this.anxiety,
    required this.anger,
    required this.sadness,
    required this.calm,
    required this.skillsUsed,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<int>(updatedAt);
    map['entry_date'] = Variable<DateTime>(entryDate);
    map['anxiety'] = Variable<int>(anxiety);
    map['anger'] = Variable<int>(anger);
    map['sadness'] = Variable<int>(sadness);
    map['calm'] = Variable<int>(calm);
    {
      map['skills_used'] = Variable<String>(
        $DiaryEntriesTable.$converterskillsUsed.toSql(skillsUsed),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  DiaryEntriesCompanion toCompanion(bool nullToAbsent) {
    return DiaryEntriesCompanion(
      id: Value(id),
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      entryDate: Value(entryDate),
      anxiety: Value(anxiety),
      anger: Value(anger),
      sadness: Value(sadness),
      calm: Value(calm),
      skillsUsed: Value(skillsUsed),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory DiaryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiaryEntry(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      entryDate: serializer.fromJson<DateTime>(json['entryDate']),
      anxiety: serializer.fromJson<int>(json['anxiety']),
      anger: serializer.fromJson<int>(json['anger']),
      sadness: serializer.fromJson<int>(json['sadness']),
      calm: serializer.fromJson<int>(json['calm']),
      skillsUsed: serializer.fromJson<List<String>>(json['skillsUsed']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'entryDate': serializer.toJson<DateTime>(entryDate),
      'anxiety': serializer.toJson<int>(anxiety),
      'anger': serializer.toJson<int>(anger),
      'sadness': serializer.toJson<int>(sadness),
      'calm': serializer.toJson<int>(calm),
      'skillsUsed': serializer.toJson<List<String>>(skillsUsed),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  DiaryEntry copyWith({
    int? id,
    String? uuid,
    int? updatedAt,
    DateTime? entryDate,
    int? anxiety,
    int? anger,
    int? sadness,
    int? calm,
    List<String>? skillsUsed,
    Value<String?> notes = const Value.absent(),
  }) => DiaryEntry(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    entryDate: entryDate ?? this.entryDate,
    anxiety: anxiety ?? this.anxiety,
    anger: anger ?? this.anger,
    sadness: sadness ?? this.sadness,
    calm: calm ?? this.calm,
    skillsUsed: skillsUsed ?? this.skillsUsed,
    notes: notes.present ? notes.value : this.notes,
  );
  DiaryEntry copyWithCompanion(DiaryEntriesCompanion data) {
    return DiaryEntry(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      anxiety: data.anxiety.present ? data.anxiety.value : this.anxiety,
      anger: data.anger.present ? data.anger.value : this.anger,
      sadness: data.sadness.present ? data.sadness.value : this.sadness,
      calm: data.calm.present ? data.calm.value : this.calm,
      skillsUsed: data.skillsUsed.present
          ? data.skillsUsed.value
          : this.skillsUsed,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiaryEntry(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('entryDate: $entryDate, ')
          ..write('anxiety: $anxiety, ')
          ..write('anger: $anger, ')
          ..write('sadness: $sadness, ')
          ..write('calm: $calm, ')
          ..write('skillsUsed: $skillsUsed, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    updatedAt,
    entryDate,
    anxiety,
    anger,
    sadness,
    calm,
    skillsUsed,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiaryEntry &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.entryDate == this.entryDate &&
          other.anxiety == this.anxiety &&
          other.anger == this.anger &&
          other.sadness == this.sadness &&
          other.calm == this.calm &&
          other.skillsUsed == this.skillsUsed &&
          other.notes == this.notes);
}

class DiaryEntriesCompanion extends UpdateCompanion<DiaryEntry> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> updatedAt;
  final Value<DateTime> entryDate;
  final Value<int> anxiety;
  final Value<int> anger;
  final Value<int> sadness;
  final Value<int> calm;
  final Value<List<String>> skillsUsed;
  final Value<String?> notes;
  const DiaryEntriesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.anxiety = const Value.absent(),
    this.anger = const Value.absent(),
    this.sadness = const Value.absent(),
    this.calm = const Value.absent(),
    this.skillsUsed = const Value.absent(),
    this.notes = const Value.absent(),
  });
  DiaryEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.anxiety = const Value.absent(),
    this.anger = const Value.absent(),
    this.sadness = const Value.absent(),
    this.calm = const Value.absent(),
    this.skillsUsed = const Value.absent(),
    this.notes = const Value.absent(),
  });
  static Insertable<DiaryEntry> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? updatedAt,
    Expression<DateTime>? entryDate,
    Expression<int>? anxiety,
    Expression<int>? anger,
    Expression<int>? sadness,
    Expression<int>? calm,
    Expression<String>? skillsUsed,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (entryDate != null) 'entry_date': entryDate,
      if (anxiety != null) 'anxiety': anxiety,
      if (anger != null) 'anger': anger,
      if (sadness != null) 'sadness': sadness,
      if (calm != null) 'calm': calm,
      if (skillsUsed != null) 'skills_used': skillsUsed,
      if (notes != null) 'notes': notes,
    });
  }

  DiaryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? updatedAt,
    Value<DateTime>? entryDate,
    Value<int>? anxiety,
    Value<int>? anger,
    Value<int>? sadness,
    Value<int>? calm,
    Value<List<String>>? skillsUsed,
    Value<String?>? notes,
  }) {
    return DiaryEntriesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      entryDate: entryDate ?? this.entryDate,
      anxiety: anxiety ?? this.anxiety,
      anger: anger ?? this.anger,
      sadness: sadness ?? this.sadness,
      calm: calm ?? this.calm,
      skillsUsed: skillsUsed ?? this.skillsUsed,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (entryDate.present) {
      map['entry_date'] = Variable<DateTime>(entryDate.value);
    }
    if (anxiety.present) {
      map['anxiety'] = Variable<int>(anxiety.value);
    }
    if (anger.present) {
      map['anger'] = Variable<int>(anger.value);
    }
    if (sadness.present) {
      map['sadness'] = Variable<int>(sadness.value);
    }
    if (calm.present) {
      map['calm'] = Variable<int>(calm.value);
    }
    if (skillsUsed.present) {
      map['skills_used'] = Variable<String>(
        $DiaryEntriesTable.$converterskillsUsed.toSql(skillsUsed.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiaryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('entryDate: $entryDate, ')
          ..write('anxiety: $anxiety, ')
          ..write('anger: $anger, ')
          ..write('sadness: $sadness, ')
          ..write('calm: $calm, ')
          ..write('skillsUsed: $skillsUsed, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $ThoughtRecordsTable extends ThoughtRecords
    with TableInfo<$ThoughtRecordsTable, ThoughtRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThoughtRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateRecordUuid,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: currentUtcEpochMs,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _triggerSituationMeta = const VerificationMeta(
    'triggerSituation',
  );
  @override
  late final GeneratedColumn<String> triggerSituation = GeneratedColumn<String>(
    'trigger_situation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _automaticThoughtMeta = const VerificationMeta(
    'automaticThought',
  );
  @override
  late final GeneratedColumn<String> automaticThought = GeneratedColumn<String>(
    'automatic_thought',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  distortions = GeneratedColumn<String>(
    'distortions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($ThoughtRecordsTable.$converterdistortions);
  static const VerificationMeta _balancedAlternativeMeta =
      const VerificationMeta('balancedAlternative');
  @override
  late final GeneratedColumn<String> balancedAlternative =
      GeneratedColumn<String>(
        'balanced_alternative',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _intensityBeforeMeta = const VerificationMeta(
    'intensityBefore',
  );
  @override
  late final GeneratedColumn<int> intensityBefore = GeneratedColumn<int>(
    'intensity_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intensityAfterMeta = const VerificationMeta(
    'intensityAfter',
  );
  @override
  late final GeneratedColumn<int> intensityAfter = GeneratedColumn<int>(
    'intensity_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sudsBeforeMeta = const VerificationMeta(
    'sudsBefore',
  );
  @override
  late final GeneratedColumn<int> sudsBefore = GeneratedColumn<int>(
    'suds_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sudsAfterMeta = const VerificationMeta(
    'sudsAfter',
  );
  @override
  late final GeneratedColumn<int> sudsAfter = GeneratedColumn<int>(
    'suds_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    updatedAt,
    createdAt,
    triggerSituation,
    automaticThought,
    distortions,
    balancedAlternative,
    intensityBefore,
    intensityAfter,
    sudsBefore,
    sudsAfter,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'thought_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThoughtRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('trigger_situation')) {
      context.handle(
        _triggerSituationMeta,
        triggerSituation.isAcceptableOrUnknown(
          data['trigger_situation']!,
          _triggerSituationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerSituationMeta);
    }
    if (data.containsKey('automatic_thought')) {
      context.handle(
        _automaticThoughtMeta,
        automaticThought.isAcceptableOrUnknown(
          data['automatic_thought']!,
          _automaticThoughtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_automaticThoughtMeta);
    }
    if (data.containsKey('balanced_alternative')) {
      context.handle(
        _balancedAlternativeMeta,
        balancedAlternative.isAcceptableOrUnknown(
          data['balanced_alternative']!,
          _balancedAlternativeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balancedAlternativeMeta);
    }
    if (data.containsKey('intensity_before')) {
      context.handle(
        _intensityBeforeMeta,
        intensityBefore.isAcceptableOrUnknown(
          data['intensity_before']!,
          _intensityBeforeMeta,
        ),
      );
    }
    if (data.containsKey('intensity_after')) {
      context.handle(
        _intensityAfterMeta,
        intensityAfter.isAcceptableOrUnknown(
          data['intensity_after']!,
          _intensityAfterMeta,
        ),
      );
    }
    if (data.containsKey('suds_before')) {
      context.handle(
        _sudsBeforeMeta,
        sudsBefore.isAcceptableOrUnknown(data['suds_before']!, _sudsBeforeMeta),
      );
    }
    if (data.containsKey('suds_after')) {
      context.handle(
        _sudsAfterMeta,
        sudsAfter.isAcceptableOrUnknown(data['suds_after']!, _sudsAfterMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ThoughtRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThoughtRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      triggerSituation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_situation'],
      )!,
      automaticThought: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}automatic_thought'],
      )!,
      distortions: $ThoughtRecordsTable.$converterdistortions.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}distortions'],
        )!,
      ),
      balancedAlternative: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}balanced_alternative'],
      )!,
      intensityBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intensity_before'],
      ),
      intensityAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intensity_after'],
      ),
      sudsBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}suds_before'],
      ),
      sudsAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}suds_after'],
      ),
    );
  }

  @override
  $ThoughtRecordsTable createAlias(String alias) {
    return $ThoughtRecordsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterdistortions =
      const StringListConverter();
}

class ThoughtRecord extends DataClass implements Insertable<ThoughtRecord> {
  final int id;
  final String uuid;
  final int updatedAt;
  final DateTime createdAt;
  final String triggerSituation;
  final String automaticThought;
  final List<String> distortions;
  final String balancedAlternative;
  final int? intensityBefore;
  final int? intensityAfter;
  final int? sudsBefore;
  final int? sudsAfter;
  const ThoughtRecord({
    required this.id,
    required this.uuid,
    required this.updatedAt,
    required this.createdAt,
    required this.triggerSituation,
    required this.automaticThought,
    required this.distortions,
    required this.balancedAlternative,
    this.intensityBefore,
    this.intensityAfter,
    this.sudsBefore,
    this.sudsAfter,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<int>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['trigger_situation'] = Variable<String>(triggerSituation);
    map['automatic_thought'] = Variable<String>(automaticThought);
    {
      map['distortions'] = Variable<String>(
        $ThoughtRecordsTable.$converterdistortions.toSql(distortions),
      );
    }
    map['balanced_alternative'] = Variable<String>(balancedAlternative);
    if (!nullToAbsent || intensityBefore != null) {
      map['intensity_before'] = Variable<int>(intensityBefore);
    }
    if (!nullToAbsent || intensityAfter != null) {
      map['intensity_after'] = Variable<int>(intensityAfter);
    }
    if (!nullToAbsent || sudsBefore != null) {
      map['suds_before'] = Variable<int>(sudsBefore);
    }
    if (!nullToAbsent || sudsAfter != null) {
      map['suds_after'] = Variable<int>(sudsAfter);
    }
    return map;
  }

  ThoughtRecordsCompanion toCompanion(bool nullToAbsent) {
    return ThoughtRecordsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
      triggerSituation: Value(triggerSituation),
      automaticThought: Value(automaticThought),
      distortions: Value(distortions),
      balancedAlternative: Value(balancedAlternative),
      intensityBefore: intensityBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(intensityBefore),
      intensityAfter: intensityAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(intensityAfter),
      sudsBefore: sudsBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(sudsBefore),
      sudsAfter: sudsAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(sudsAfter),
    );
  }

  factory ThoughtRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThoughtRecord(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      triggerSituation: serializer.fromJson<String>(json['triggerSituation']),
      automaticThought: serializer.fromJson<String>(json['automaticThought']),
      distortions: serializer.fromJson<List<String>>(json['distortions']),
      balancedAlternative: serializer.fromJson<String>(
        json['balancedAlternative'],
      ),
      intensityBefore: serializer.fromJson<int?>(json['intensityBefore']),
      intensityAfter: serializer.fromJson<int?>(json['intensityAfter']),
      sudsBefore: serializer.fromJson<int?>(json['sudsBefore']),
      sudsAfter: serializer.fromJson<int?>(json['sudsAfter']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'triggerSituation': serializer.toJson<String>(triggerSituation),
      'automaticThought': serializer.toJson<String>(automaticThought),
      'distortions': serializer.toJson<List<String>>(distortions),
      'balancedAlternative': serializer.toJson<String>(balancedAlternative),
      'intensityBefore': serializer.toJson<int?>(intensityBefore),
      'intensityAfter': serializer.toJson<int?>(intensityAfter),
      'sudsBefore': serializer.toJson<int?>(sudsBefore),
      'sudsAfter': serializer.toJson<int?>(sudsAfter),
    };
  }

  ThoughtRecord copyWith({
    int? id,
    String? uuid,
    int? updatedAt,
    DateTime? createdAt,
    String? triggerSituation,
    String? automaticThought,
    List<String>? distortions,
    String? balancedAlternative,
    Value<int?> intensityBefore = const Value.absent(),
    Value<int?> intensityAfter = const Value.absent(),
    Value<int?> sudsBefore = const Value.absent(),
    Value<int?> sudsAfter = const Value.absent(),
  }) => ThoughtRecord(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
    triggerSituation: triggerSituation ?? this.triggerSituation,
    automaticThought: automaticThought ?? this.automaticThought,
    distortions: distortions ?? this.distortions,
    balancedAlternative: balancedAlternative ?? this.balancedAlternative,
    intensityBefore: intensityBefore.present
        ? intensityBefore.value
        : this.intensityBefore,
    intensityAfter: intensityAfter.present
        ? intensityAfter.value
        : this.intensityAfter,
    sudsBefore: sudsBefore.present ? sudsBefore.value : this.sudsBefore,
    sudsAfter: sudsAfter.present ? sudsAfter.value : this.sudsAfter,
  );
  ThoughtRecord copyWithCompanion(ThoughtRecordsCompanion data) {
    return ThoughtRecord(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      triggerSituation: data.triggerSituation.present
          ? data.triggerSituation.value
          : this.triggerSituation,
      automaticThought: data.automaticThought.present
          ? data.automaticThought.value
          : this.automaticThought,
      distortions: data.distortions.present
          ? data.distortions.value
          : this.distortions,
      balancedAlternative: data.balancedAlternative.present
          ? data.balancedAlternative.value
          : this.balancedAlternative,
      intensityBefore: data.intensityBefore.present
          ? data.intensityBefore.value
          : this.intensityBefore,
      intensityAfter: data.intensityAfter.present
          ? data.intensityAfter.value
          : this.intensityAfter,
      sudsBefore: data.sudsBefore.present
          ? data.sudsBefore.value
          : this.sudsBefore,
      sudsAfter: data.sudsAfter.present ? data.sudsAfter.value : this.sudsAfter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ThoughtRecord(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('triggerSituation: $triggerSituation, ')
          ..write('automaticThought: $automaticThought, ')
          ..write('distortions: $distortions, ')
          ..write('balancedAlternative: $balancedAlternative, ')
          ..write('intensityBefore: $intensityBefore, ')
          ..write('intensityAfter: $intensityAfter, ')
          ..write('sudsBefore: $sudsBefore, ')
          ..write('sudsAfter: $sudsAfter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    updatedAt,
    createdAt,
    triggerSituation,
    automaticThought,
    distortions,
    balancedAlternative,
    intensityBefore,
    intensityAfter,
    sudsBefore,
    sudsAfter,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThoughtRecord &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt &&
          other.triggerSituation == this.triggerSituation &&
          other.automaticThought == this.automaticThought &&
          other.distortions == this.distortions &&
          other.balancedAlternative == this.balancedAlternative &&
          other.intensityBefore == this.intensityBefore &&
          other.intensityAfter == this.intensityAfter &&
          other.sudsBefore == this.sudsBefore &&
          other.sudsAfter == this.sudsAfter);
}

class ThoughtRecordsCompanion extends UpdateCompanion<ThoughtRecord> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> updatedAt;
  final Value<DateTime> createdAt;
  final Value<String> triggerSituation;
  final Value<String> automaticThought;
  final Value<List<String>> distortions;
  final Value<String> balancedAlternative;
  final Value<int?> intensityBefore;
  final Value<int?> intensityAfter;
  final Value<int?> sudsBefore;
  final Value<int?> sudsAfter;
  const ThoughtRecordsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.triggerSituation = const Value.absent(),
    this.automaticThought = const Value.absent(),
    this.distortions = const Value.absent(),
    this.balancedAlternative = const Value.absent(),
    this.intensityBefore = const Value.absent(),
    this.intensityAfter = const Value.absent(),
    this.sudsBefore = const Value.absent(),
    this.sudsAfter = const Value.absent(),
  });
  ThoughtRecordsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    required String triggerSituation,
    required String automaticThought,
    this.distortions = const Value.absent(),
    required String balancedAlternative,
    this.intensityBefore = const Value.absent(),
    this.intensityAfter = const Value.absent(),
    this.sudsBefore = const Value.absent(),
    this.sudsAfter = const Value.absent(),
  }) : triggerSituation = Value(triggerSituation),
       automaticThought = Value(automaticThought),
       balancedAlternative = Value(balancedAlternative);
  static Insertable<ThoughtRecord> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<String>? triggerSituation,
    Expression<String>? automaticThought,
    Expression<String>? distortions,
    Expression<String>? balancedAlternative,
    Expression<int>? intensityBefore,
    Expression<int>? intensityAfter,
    Expression<int>? sudsBefore,
    Expression<int>? sudsAfter,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (triggerSituation != null) 'trigger_situation': triggerSituation,
      if (automaticThought != null) 'automatic_thought': automaticThought,
      if (distortions != null) 'distortions': distortions,
      if (balancedAlternative != null)
        'balanced_alternative': balancedAlternative,
      if (intensityBefore != null) 'intensity_before': intensityBefore,
      if (intensityAfter != null) 'intensity_after': intensityAfter,
      if (sudsBefore != null) 'suds_before': sudsBefore,
      if (sudsAfter != null) 'suds_after': sudsAfter,
    });
  }

  ThoughtRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? updatedAt,
    Value<DateTime>? createdAt,
    Value<String>? triggerSituation,
    Value<String>? automaticThought,
    Value<List<String>>? distortions,
    Value<String>? balancedAlternative,
    Value<int?>? intensityBefore,
    Value<int?>? intensityAfter,
    Value<int?>? sudsBefore,
    Value<int?>? sudsAfter,
  }) {
    return ThoughtRecordsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      triggerSituation: triggerSituation ?? this.triggerSituation,
      automaticThought: automaticThought ?? this.automaticThought,
      distortions: distortions ?? this.distortions,
      balancedAlternative: balancedAlternative ?? this.balancedAlternative,
      intensityBefore: intensityBefore ?? this.intensityBefore,
      intensityAfter: intensityAfter ?? this.intensityAfter,
      sudsBefore: sudsBefore ?? this.sudsBefore,
      sudsAfter: sudsAfter ?? this.sudsAfter,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (triggerSituation.present) {
      map['trigger_situation'] = Variable<String>(triggerSituation.value);
    }
    if (automaticThought.present) {
      map['automatic_thought'] = Variable<String>(automaticThought.value);
    }
    if (distortions.present) {
      map['distortions'] = Variable<String>(
        $ThoughtRecordsTable.$converterdistortions.toSql(distortions.value),
      );
    }
    if (balancedAlternative.present) {
      map['balanced_alternative'] = Variable<String>(balancedAlternative.value);
    }
    if (intensityBefore.present) {
      map['intensity_before'] = Variable<int>(intensityBefore.value);
    }
    if (intensityAfter.present) {
      map['intensity_after'] = Variable<int>(intensityAfter.value);
    }
    if (sudsBefore.present) {
      map['suds_before'] = Variable<int>(sudsBefore.value);
    }
    if (sudsAfter.present) {
      map['suds_after'] = Variable<int>(sudsAfter.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThoughtRecordsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('triggerSituation: $triggerSituation, ')
          ..write('automaticThought: $automaticThought, ')
          ..write('distortions: $distortions, ')
          ..write('balancedAlternative: $balancedAlternative, ')
          ..write('intensityBefore: $intensityBefore, ')
          ..write('intensityAfter: $intensityAfter, ')
          ..write('sudsBefore: $sudsBefore, ')
          ..write('sudsAfter: $sudsAfter')
          ..write(')'))
        .toString();
  }
}

class $SafetyPlanItemsTable extends SafetyPlanItems
    with TableInfo<$SafetyPlanItemsTable, SafetyPlanItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SafetyPlanItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateRecordUuid,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: currentUtcEpochMs,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    updatedAt,
    category,
    title,
    details,
    phone,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'safety_plan_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SafetyPlanItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SafetyPlanItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SafetyPlanItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $SafetyPlanItemsTable createAlias(String alias) {
    return $SafetyPlanItemsTable(attachedDatabase, alias);
  }
}

class SafetyPlanItem extends DataClass implements Insertable<SafetyPlanItem> {
  final int id;
  final String uuid;
  final int updatedAt;
  final String category;
  final String title;
  final String? details;
  final String? phone;
  final int sortOrder;
  const SafetyPlanItem({
    required this.id,
    required this.uuid,
    required this.updatedAt,
    required this.category,
    required this.title,
    this.details,
    this.phone,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<int>(updatedAt);
    map['category'] = Variable<String>(category);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  SafetyPlanItemsCompanion toCompanion(bool nullToAbsent) {
    return SafetyPlanItemsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      category: Value(category),
      title: Value(title),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      sortOrder: Value(sortOrder),
    );
  }

  factory SafetyPlanItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SafetyPlanItem(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      category: serializer.fromJson<String>(json['category']),
      title: serializer.fromJson<String>(json['title']),
      details: serializer.fromJson<String?>(json['details']),
      phone: serializer.fromJson<String?>(json['phone']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'category': serializer.toJson<String>(category),
      'title': serializer.toJson<String>(title),
      'details': serializer.toJson<String?>(details),
      'phone': serializer.toJson<String?>(phone),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  SafetyPlanItem copyWith({
    int? id,
    String? uuid,
    int? updatedAt,
    String? category,
    String? title,
    Value<String?> details = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    int? sortOrder,
  }) => SafetyPlanItem(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    category: category ?? this.category,
    title: title ?? this.title,
    details: details.present ? details.value : this.details,
    phone: phone.present ? phone.value : this.phone,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  SafetyPlanItem copyWithCompanion(SafetyPlanItemsCompanion data) {
    return SafetyPlanItem(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      details: data.details.present ? data.details.value : this.details,
      phone: data.phone.present ? data.phone.value : this.phone,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SafetyPlanItem(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('details: $details, ')
          ..write('phone: $phone, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    updatedAt,
    category,
    title,
    details,
    phone,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SafetyPlanItem &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.category == this.category &&
          other.title == this.title &&
          other.details == this.details &&
          other.phone == this.phone &&
          other.sortOrder == this.sortOrder);
}

class SafetyPlanItemsCompanion extends UpdateCompanion<SafetyPlanItem> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> updatedAt;
  final Value<String> category;
  final Value<String> title;
  final Value<String?> details;
  final Value<String?> phone;
  final Value<int> sortOrder;
  const SafetyPlanItemsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.details = const Value.absent(),
    this.phone = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  SafetyPlanItemsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String category,
    required String title,
    this.details = const Value.absent(),
    this.phone = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : category = Value(category),
       title = Value(title);
  static Insertable<SafetyPlanItem> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? updatedAt,
    Expression<String>? category,
    Expression<String>? title,
    Expression<String>? details,
    Expression<String>? phone,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (details != null) 'details': details,
      if (phone != null) 'phone': phone,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  SafetyPlanItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? updatedAt,
    Value<String>? category,
    Value<String>? title,
    Value<String?>? details,
    Value<String?>? phone,
    Value<int>? sortOrder,
  }) {
    return SafetyPlanItemsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      title: title ?? this.title,
      details: details ?? this.details,
      phone: phone ?? this.phone,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SafetyPlanItemsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('details: $details, ')
          ..write('phone: $phone, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final String key;
  final String value;
  const AppMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaData copyWith({String? key, String? value}) =>
      AppMetaData(key: key ?? this.key, value: value ?? this.value);
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SkillSessionLogsTable extends SkillSessionLogs
    with TableInfo<$SkillSessionLogsTable, SkillSessionLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SkillSessionLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateRecordUuid,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: currentUtcEpochMs,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _skillIdMeta = const VerificationMeta(
    'skillId',
  );
  @override
  late final GeneratedColumn<String> skillId = GeneratedColumn<String>(
    'skill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skillTitleMeta = const VerificationMeta(
    'skillTitle',
  );
  @override
  late final GeneratedColumn<String> skillTitle = GeneratedColumn<String>(
    'skill_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sudsBeforeMeta = const VerificationMeta(
    'sudsBefore',
  );
  @override
  late final GeneratedColumn<int> sudsBefore = GeneratedColumn<int>(
    'suds_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sudsAfterMeta = const VerificationMeta(
    'sudsAfter',
  );
  @override
  late final GeneratedColumn<int> sudsAfter = GeneratedColumn<int>(
    'suds_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    updatedAt,
    completedAt,
    skillId,
    skillTitle,
    source,
    sudsBefore,
    sudsAfter,
    durationSeconds,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'skill_session_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SkillSessionLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('skill_id')) {
      context.handle(
        _skillIdMeta,
        skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_skillIdMeta);
    }
    if (data.containsKey('skill_title')) {
      context.handle(
        _skillTitleMeta,
        skillTitle.isAcceptableOrUnknown(data['skill_title']!, _skillTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_skillTitleMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('suds_before')) {
      context.handle(
        _sudsBeforeMeta,
        sudsBefore.isAcceptableOrUnknown(data['suds_before']!, _sudsBeforeMeta),
      );
    }
    if (data.containsKey('suds_after')) {
      context.handle(
        _sudsAfterMeta,
        sudsAfter.isAcceptableOrUnknown(data['suds_after']!, _sudsAfterMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SkillSessionLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SkillSessionLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      skillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_id'],
      )!,
      skillTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_title'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sudsBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}suds_before'],
      ),
      sudsAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}suds_after'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $SkillSessionLogsTable createAlias(String alias) {
    return $SkillSessionLogsTable(attachedDatabase, alias);
  }
}

class SkillSessionLog extends DataClass implements Insertable<SkillSessionLog> {
  final int id;
  final String uuid;
  final int updatedAt;
  final DateTime completedAt;
  final String skillId;
  final String skillTitle;
  final String source;
  final int? sudsBefore;
  final int? sudsAfter;
  final int? durationSeconds;
  final String? notes;
  const SkillSessionLog({
    required this.id,
    required this.uuid,
    required this.updatedAt,
    required this.completedAt,
    required this.skillId,
    required this.skillTitle,
    required this.source,
    this.sudsBefore,
    this.sudsAfter,
    this.durationSeconds,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<int>(updatedAt);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['skill_id'] = Variable<String>(skillId);
    map['skill_title'] = Variable<String>(skillTitle);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sudsBefore != null) {
      map['suds_before'] = Variable<int>(sudsBefore);
    }
    if (!nullToAbsent || sudsAfter != null) {
      map['suds_after'] = Variable<int>(sudsAfter);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  SkillSessionLogsCompanion toCompanion(bool nullToAbsent) {
    return SkillSessionLogsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      completedAt: Value(completedAt),
      skillId: Value(skillId),
      skillTitle: Value(skillTitle),
      source: Value(source),
      sudsBefore: sudsBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(sudsBefore),
      sudsAfter: sudsAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(sudsAfter),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory SkillSessionLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SkillSessionLog(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      skillId: serializer.fromJson<String>(json['skillId']),
      skillTitle: serializer.fromJson<String>(json['skillTitle']),
      source: serializer.fromJson<String>(json['source']),
      sudsBefore: serializer.fromJson<int?>(json['sudsBefore']),
      sudsAfter: serializer.fromJson<int?>(json['sudsAfter']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'skillId': serializer.toJson<String>(skillId),
      'skillTitle': serializer.toJson<String>(skillTitle),
      'source': serializer.toJson<String>(source),
      'sudsBefore': serializer.toJson<int?>(sudsBefore),
      'sudsAfter': serializer.toJson<int?>(sudsAfter),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  SkillSessionLog copyWith({
    int? id,
    String? uuid,
    int? updatedAt,
    DateTime? completedAt,
    String? skillId,
    String? skillTitle,
    String? source,
    Value<int?> sudsBefore = const Value.absent(),
    Value<int?> sudsAfter = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => SkillSessionLog(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    completedAt: completedAt ?? this.completedAt,
    skillId: skillId ?? this.skillId,
    skillTitle: skillTitle ?? this.skillTitle,
    source: source ?? this.source,
    sudsBefore: sudsBefore.present ? sudsBefore.value : this.sudsBefore,
    sudsAfter: sudsAfter.present ? sudsAfter.value : this.sudsAfter,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    notes: notes.present ? notes.value : this.notes,
  );
  SkillSessionLog copyWithCompanion(SkillSessionLogsCompanion data) {
    return SkillSessionLog(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      skillTitle: data.skillTitle.present
          ? data.skillTitle.value
          : this.skillTitle,
      source: data.source.present ? data.source.value : this.source,
      sudsBefore: data.sudsBefore.present
          ? data.sudsBefore.value
          : this.sudsBefore,
      sudsAfter: data.sudsAfter.present ? data.sudsAfter.value : this.sudsAfter,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SkillSessionLog(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('skillId: $skillId, ')
          ..write('skillTitle: $skillTitle, ')
          ..write('source: $source, ')
          ..write('sudsBefore: $sudsBefore, ')
          ..write('sudsAfter: $sudsAfter, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    updatedAt,
    completedAt,
    skillId,
    skillTitle,
    source,
    sudsBefore,
    sudsAfter,
    durationSeconds,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SkillSessionLog &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt &&
          other.skillId == this.skillId &&
          other.skillTitle == this.skillTitle &&
          other.source == this.source &&
          other.sudsBefore == this.sudsBefore &&
          other.sudsAfter == this.sudsAfter &&
          other.durationSeconds == this.durationSeconds &&
          other.notes == this.notes);
}

class SkillSessionLogsCompanion extends UpdateCompanion<SkillSessionLog> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> updatedAt;
  final Value<DateTime> completedAt;
  final Value<String> skillId;
  final Value<String> skillTitle;
  final Value<String> source;
  final Value<int?> sudsBefore;
  final Value<int?> sudsAfter;
  final Value<int?> durationSeconds;
  final Value<String?> notes;
  const SkillSessionLogsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.skillId = const Value.absent(),
    this.skillTitle = const Value.absent(),
    this.source = const Value.absent(),
    this.sudsBefore = const Value.absent(),
    this.sudsAfter = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.notes = const Value.absent(),
  });
  SkillSessionLogsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    required String skillId,
    required String skillTitle,
    required String source,
    this.sudsBefore = const Value.absent(),
    this.sudsAfter = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.notes = const Value.absent(),
  }) : skillId = Value(skillId),
       skillTitle = Value(skillTitle),
       source = Value(source);
  static Insertable<SkillSessionLog> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? updatedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? skillId,
    Expression<String>? skillTitle,
    Expression<String>? source,
    Expression<int>? sudsBefore,
    Expression<int>? sudsAfter,
    Expression<int>? durationSeconds,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (skillId != null) 'skill_id': skillId,
      if (skillTitle != null) 'skill_title': skillTitle,
      if (source != null) 'source': source,
      if (sudsBefore != null) 'suds_before': sudsBefore,
      if (sudsAfter != null) 'suds_after': sudsAfter,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (notes != null) 'notes': notes,
    });
  }

  SkillSessionLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? updatedAt,
    Value<DateTime>? completedAt,
    Value<String>? skillId,
    Value<String>? skillTitle,
    Value<String>? source,
    Value<int?>? sudsBefore,
    Value<int?>? sudsAfter,
    Value<int?>? durationSeconds,
    Value<String?>? notes,
  }) {
    return SkillSessionLogsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      skillId: skillId ?? this.skillId,
      skillTitle: skillTitle ?? this.skillTitle,
      source: source ?? this.source,
      sudsBefore: sudsBefore ?? this.sudsBefore,
      sudsAfter: sudsAfter ?? this.sudsAfter,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (skillId.present) {
      map['skill_id'] = Variable<String>(skillId.value);
    }
    if (skillTitle.present) {
      map['skill_title'] = Variable<String>(skillTitle.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sudsBefore.present) {
      map['suds_before'] = Variable<int>(sudsBefore.value);
    }
    if (sudsAfter.present) {
      map['suds_after'] = Variable<int>(sudsAfter.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SkillSessionLogsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('skillId: $skillId, ')
          ..write('skillTitle: $skillTitle, ')
          ..write('source: $source, ')
          ..write('sudsBefore: $sudsBefore, ')
          ..write('sudsAfter: $sudsAfter, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $DiaryCardsTable extends DiaryCards
    with TableInfo<$DiaryCardsTable, DiaryCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiaryCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateRecordUuid,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: currentUtcEpochMs,
  );
  static const VerificationMeta _cardDateMeta = const VerificationMeta(
    'cardDate',
  );
  @override
  late final GeneratedColumn<String> cardDate = GeneratedColumn<String>(
    'card_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sleepHoursMeta = const VerificationMeta(
    'sleepHours',
  );
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
    'sleep_hours',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(7.0),
  );
  static const VerificationMeta _anxietyMeta = const VerificationMeta(
    'anxiety',
  );
  @override
  late final GeneratedColumn<int> anxiety = GeneratedColumn<int>(
    'anxiety',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _angerMeta = const VerificationMeta('anger');
  @override
  late final GeneratedColumn<int> anger = GeneratedColumn<int>(
    'anger',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sadnessMeta = const VerificationMeta(
    'sadness',
  );
  @override
  late final GeneratedColumn<int> sadness = GeneratedColumn<int>(
    'sadness',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shameMeta = const VerificationMeta('shame');
  @override
  late final GeneratedColumn<int> shame = GeneratedColumn<int>(
    'shame',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _joyMeta = const VerificationMeta('joy');
  @override
  late final GeneratedColumn<int> joy = GeneratedColumn<int>(
    'joy',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _urgeWithdrawMeta = const VerificationMeta(
    'urgeWithdraw',
  );
  @override
  late final GeneratedColumn<int> urgeWithdraw = GeneratedColumn<int>(
    'urge_withdraw',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _urgeAvoidMeta = const VerificationMeta(
    'urgeAvoid',
  );
  @override
  late final GeneratedColumn<int> urgeAvoid = GeneratedColumn<int>(
    'urge_avoid',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _urgeRuminateMeta = const VerificationMeta(
    'urgeRuminate',
  );
  @override
  late final GeneratedColumn<int> urgeRuminate = GeneratedColumn<int>(
    'urge_ruminate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _urgeSnapMeta = const VerificationMeta(
    'urgeSnap',
  );
  @override
  late final GeneratedColumn<int> urgeSnap = GeneratedColumn<int>(
    'urge_snap',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  skillsPracticed = GeneratedColumn<String>(
    'skills_practiced',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($DiaryCardsTable.$converterskillsPracticed);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    updatedAt,
    cardDate,
    sleepHours,
    anxiety,
    anger,
    sadness,
    shame,
    joy,
    urgeWithdraw,
    urgeAvoid,
    urgeRuminate,
    urgeSnap,
    skillsPracticed,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diary_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiaryCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('card_date')) {
      context.handle(
        _cardDateMeta,
        cardDate.isAcceptableOrUnknown(data['card_date']!, _cardDateMeta),
      );
    } else if (isInserting) {
      context.missing(_cardDateMeta);
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
        _sleepHoursMeta,
        sleepHours.isAcceptableOrUnknown(data['sleep_hours']!, _sleepHoursMeta),
      );
    }
    if (data.containsKey('anxiety')) {
      context.handle(
        _anxietyMeta,
        anxiety.isAcceptableOrUnknown(data['anxiety']!, _anxietyMeta),
      );
    }
    if (data.containsKey('anger')) {
      context.handle(
        _angerMeta,
        anger.isAcceptableOrUnknown(data['anger']!, _angerMeta),
      );
    }
    if (data.containsKey('sadness')) {
      context.handle(
        _sadnessMeta,
        sadness.isAcceptableOrUnknown(data['sadness']!, _sadnessMeta),
      );
    }
    if (data.containsKey('shame')) {
      context.handle(
        _shameMeta,
        shame.isAcceptableOrUnknown(data['shame']!, _shameMeta),
      );
    }
    if (data.containsKey('joy')) {
      context.handle(
        _joyMeta,
        joy.isAcceptableOrUnknown(data['joy']!, _joyMeta),
      );
    }
    if (data.containsKey('urge_withdraw')) {
      context.handle(
        _urgeWithdrawMeta,
        urgeWithdraw.isAcceptableOrUnknown(
          data['urge_withdraw']!,
          _urgeWithdrawMeta,
        ),
      );
    }
    if (data.containsKey('urge_avoid')) {
      context.handle(
        _urgeAvoidMeta,
        urgeAvoid.isAcceptableOrUnknown(data['urge_avoid']!, _urgeAvoidMeta),
      );
    }
    if (data.containsKey('urge_ruminate')) {
      context.handle(
        _urgeRuminateMeta,
        urgeRuminate.isAcceptableOrUnknown(
          data['urge_ruminate']!,
          _urgeRuminateMeta,
        ),
      );
    }
    if (data.containsKey('urge_snap')) {
      context.handle(
        _urgeSnapMeta,
        urgeSnap.isAcceptableOrUnknown(data['urge_snap']!, _urgeSnapMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiaryCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiaryCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      cardDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_date'],
      )!,
      sleepHours: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sleep_hours'],
      )!,
      anxiety: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anxiety'],
      )!,
      anger: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anger'],
      )!,
      sadness: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sadness'],
      )!,
      shame: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shame'],
      )!,
      joy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}joy'],
      )!,
      urgeWithdraw: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urge_withdraw'],
      )!,
      urgeAvoid: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urge_avoid'],
      )!,
      urgeRuminate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urge_ruminate'],
      )!,
      urgeSnap: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urge_snap'],
      )!,
      skillsPracticed: $DiaryCardsTable.$converterskillsPracticed.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}skills_practiced'],
        )!,
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $DiaryCardsTable createAlias(String alias) {
    return $DiaryCardsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterskillsPracticed =
      const StringListConverter();
}

class DiaryCard extends DataClass implements Insertable<DiaryCard> {
  final int id;
  final String uuid;
  final int updatedAt;
  final String cardDate;
  final double sleepHours;
  final int anxiety;
  final int anger;
  final int sadness;
  final int shame;
  final int joy;
  final int urgeWithdraw;
  final int urgeAvoid;
  final int urgeRuminate;
  final int urgeSnap;
  final List<String> skillsPracticed;
  final String? notes;
  const DiaryCard({
    required this.id,
    required this.uuid,
    required this.updatedAt,
    required this.cardDate,
    required this.sleepHours,
    required this.anxiety,
    required this.anger,
    required this.sadness,
    required this.shame,
    required this.joy,
    required this.urgeWithdraw,
    required this.urgeAvoid,
    required this.urgeRuminate,
    required this.urgeSnap,
    required this.skillsPracticed,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<int>(updatedAt);
    map['card_date'] = Variable<String>(cardDate);
    map['sleep_hours'] = Variable<double>(sleepHours);
    map['anxiety'] = Variable<int>(anxiety);
    map['anger'] = Variable<int>(anger);
    map['sadness'] = Variable<int>(sadness);
    map['shame'] = Variable<int>(shame);
    map['joy'] = Variable<int>(joy);
    map['urge_withdraw'] = Variable<int>(urgeWithdraw);
    map['urge_avoid'] = Variable<int>(urgeAvoid);
    map['urge_ruminate'] = Variable<int>(urgeRuminate);
    map['urge_snap'] = Variable<int>(urgeSnap);
    {
      map['skills_practiced'] = Variable<String>(
        $DiaryCardsTable.$converterskillsPracticed.toSql(skillsPracticed),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  DiaryCardsCompanion toCompanion(bool nullToAbsent) {
    return DiaryCardsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      cardDate: Value(cardDate),
      sleepHours: Value(sleepHours),
      anxiety: Value(anxiety),
      anger: Value(anger),
      sadness: Value(sadness),
      shame: Value(shame),
      joy: Value(joy),
      urgeWithdraw: Value(urgeWithdraw),
      urgeAvoid: Value(urgeAvoid),
      urgeRuminate: Value(urgeRuminate),
      urgeSnap: Value(urgeSnap),
      skillsPracticed: Value(skillsPracticed),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory DiaryCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiaryCard(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      cardDate: serializer.fromJson<String>(json['cardDate']),
      sleepHours: serializer.fromJson<double>(json['sleepHours']),
      anxiety: serializer.fromJson<int>(json['anxiety']),
      anger: serializer.fromJson<int>(json['anger']),
      sadness: serializer.fromJson<int>(json['sadness']),
      shame: serializer.fromJson<int>(json['shame']),
      joy: serializer.fromJson<int>(json['joy']),
      urgeWithdraw: serializer.fromJson<int>(json['urgeWithdraw']),
      urgeAvoid: serializer.fromJson<int>(json['urgeAvoid']),
      urgeRuminate: serializer.fromJson<int>(json['urgeRuminate']),
      urgeSnap: serializer.fromJson<int>(json['urgeSnap']),
      skillsPracticed: serializer.fromJson<List<String>>(
        json['skillsPracticed'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'cardDate': serializer.toJson<String>(cardDate),
      'sleepHours': serializer.toJson<double>(sleepHours),
      'anxiety': serializer.toJson<int>(anxiety),
      'anger': serializer.toJson<int>(anger),
      'sadness': serializer.toJson<int>(sadness),
      'shame': serializer.toJson<int>(shame),
      'joy': serializer.toJson<int>(joy),
      'urgeWithdraw': serializer.toJson<int>(urgeWithdraw),
      'urgeAvoid': serializer.toJson<int>(urgeAvoid),
      'urgeRuminate': serializer.toJson<int>(urgeRuminate),
      'urgeSnap': serializer.toJson<int>(urgeSnap),
      'skillsPracticed': serializer.toJson<List<String>>(skillsPracticed),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  DiaryCard copyWith({
    int? id,
    String? uuid,
    int? updatedAt,
    String? cardDate,
    double? sleepHours,
    int? anxiety,
    int? anger,
    int? sadness,
    int? shame,
    int? joy,
    int? urgeWithdraw,
    int? urgeAvoid,
    int? urgeRuminate,
    int? urgeSnap,
    List<String>? skillsPracticed,
    Value<String?> notes = const Value.absent(),
  }) => DiaryCard(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    cardDate: cardDate ?? this.cardDate,
    sleepHours: sleepHours ?? this.sleepHours,
    anxiety: anxiety ?? this.anxiety,
    anger: anger ?? this.anger,
    sadness: sadness ?? this.sadness,
    shame: shame ?? this.shame,
    joy: joy ?? this.joy,
    urgeWithdraw: urgeWithdraw ?? this.urgeWithdraw,
    urgeAvoid: urgeAvoid ?? this.urgeAvoid,
    urgeRuminate: urgeRuminate ?? this.urgeRuminate,
    urgeSnap: urgeSnap ?? this.urgeSnap,
    skillsPracticed: skillsPracticed ?? this.skillsPracticed,
    notes: notes.present ? notes.value : this.notes,
  );
  DiaryCard copyWithCompanion(DiaryCardsCompanion data) {
    return DiaryCard(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      cardDate: data.cardDate.present ? data.cardDate.value : this.cardDate,
      sleepHours: data.sleepHours.present
          ? data.sleepHours.value
          : this.sleepHours,
      anxiety: data.anxiety.present ? data.anxiety.value : this.anxiety,
      anger: data.anger.present ? data.anger.value : this.anger,
      sadness: data.sadness.present ? data.sadness.value : this.sadness,
      shame: data.shame.present ? data.shame.value : this.shame,
      joy: data.joy.present ? data.joy.value : this.joy,
      urgeWithdraw: data.urgeWithdraw.present
          ? data.urgeWithdraw.value
          : this.urgeWithdraw,
      urgeAvoid: data.urgeAvoid.present ? data.urgeAvoid.value : this.urgeAvoid,
      urgeRuminate: data.urgeRuminate.present
          ? data.urgeRuminate.value
          : this.urgeRuminate,
      urgeSnap: data.urgeSnap.present ? data.urgeSnap.value : this.urgeSnap,
      skillsPracticed: data.skillsPracticed.present
          ? data.skillsPracticed.value
          : this.skillsPracticed,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiaryCard(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('cardDate: $cardDate, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('anxiety: $anxiety, ')
          ..write('anger: $anger, ')
          ..write('sadness: $sadness, ')
          ..write('shame: $shame, ')
          ..write('joy: $joy, ')
          ..write('urgeWithdraw: $urgeWithdraw, ')
          ..write('urgeAvoid: $urgeAvoid, ')
          ..write('urgeRuminate: $urgeRuminate, ')
          ..write('urgeSnap: $urgeSnap, ')
          ..write('skillsPracticed: $skillsPracticed, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    updatedAt,
    cardDate,
    sleepHours,
    anxiety,
    anger,
    sadness,
    shame,
    joy,
    urgeWithdraw,
    urgeAvoid,
    urgeRuminate,
    urgeSnap,
    skillsPracticed,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiaryCard &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.cardDate == this.cardDate &&
          other.sleepHours == this.sleepHours &&
          other.anxiety == this.anxiety &&
          other.anger == this.anger &&
          other.sadness == this.sadness &&
          other.shame == this.shame &&
          other.joy == this.joy &&
          other.urgeWithdraw == this.urgeWithdraw &&
          other.urgeAvoid == this.urgeAvoid &&
          other.urgeRuminate == this.urgeRuminate &&
          other.urgeSnap == this.urgeSnap &&
          other.skillsPracticed == this.skillsPracticed &&
          other.notes == this.notes);
}

class DiaryCardsCompanion extends UpdateCompanion<DiaryCard> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> updatedAt;
  final Value<String> cardDate;
  final Value<double> sleepHours;
  final Value<int> anxiety;
  final Value<int> anger;
  final Value<int> sadness;
  final Value<int> shame;
  final Value<int> joy;
  final Value<int> urgeWithdraw;
  final Value<int> urgeAvoid;
  final Value<int> urgeRuminate;
  final Value<int> urgeSnap;
  final Value<List<String>> skillsPracticed;
  final Value<String?> notes;
  const DiaryCardsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.cardDate = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.anxiety = const Value.absent(),
    this.anger = const Value.absent(),
    this.sadness = const Value.absent(),
    this.shame = const Value.absent(),
    this.joy = const Value.absent(),
    this.urgeWithdraw = const Value.absent(),
    this.urgeAvoid = const Value.absent(),
    this.urgeRuminate = const Value.absent(),
    this.urgeSnap = const Value.absent(),
    this.skillsPracticed = const Value.absent(),
    this.notes = const Value.absent(),
  });
  DiaryCardsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String cardDate,
    this.sleepHours = const Value.absent(),
    this.anxiety = const Value.absent(),
    this.anger = const Value.absent(),
    this.sadness = const Value.absent(),
    this.shame = const Value.absent(),
    this.joy = const Value.absent(),
    this.urgeWithdraw = const Value.absent(),
    this.urgeAvoid = const Value.absent(),
    this.urgeRuminate = const Value.absent(),
    this.urgeSnap = const Value.absent(),
    this.skillsPracticed = const Value.absent(),
    this.notes = const Value.absent(),
  }) : cardDate = Value(cardDate);
  static Insertable<DiaryCard> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? updatedAt,
    Expression<String>? cardDate,
    Expression<double>? sleepHours,
    Expression<int>? anxiety,
    Expression<int>? anger,
    Expression<int>? sadness,
    Expression<int>? shame,
    Expression<int>? joy,
    Expression<int>? urgeWithdraw,
    Expression<int>? urgeAvoid,
    Expression<int>? urgeRuminate,
    Expression<int>? urgeSnap,
    Expression<String>? skillsPracticed,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (cardDate != null) 'card_date': cardDate,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (anxiety != null) 'anxiety': anxiety,
      if (anger != null) 'anger': anger,
      if (sadness != null) 'sadness': sadness,
      if (shame != null) 'shame': shame,
      if (joy != null) 'joy': joy,
      if (urgeWithdraw != null) 'urge_withdraw': urgeWithdraw,
      if (urgeAvoid != null) 'urge_avoid': urgeAvoid,
      if (urgeRuminate != null) 'urge_ruminate': urgeRuminate,
      if (urgeSnap != null) 'urge_snap': urgeSnap,
      if (skillsPracticed != null) 'skills_practiced': skillsPracticed,
      if (notes != null) 'notes': notes,
    });
  }

  DiaryCardsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? updatedAt,
    Value<String>? cardDate,
    Value<double>? sleepHours,
    Value<int>? anxiety,
    Value<int>? anger,
    Value<int>? sadness,
    Value<int>? shame,
    Value<int>? joy,
    Value<int>? urgeWithdraw,
    Value<int>? urgeAvoid,
    Value<int>? urgeRuminate,
    Value<int>? urgeSnap,
    Value<List<String>>? skillsPracticed,
    Value<String?>? notes,
  }) {
    return DiaryCardsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      cardDate: cardDate ?? this.cardDate,
      sleepHours: sleepHours ?? this.sleepHours,
      anxiety: anxiety ?? this.anxiety,
      anger: anger ?? this.anger,
      sadness: sadness ?? this.sadness,
      shame: shame ?? this.shame,
      joy: joy ?? this.joy,
      urgeWithdraw: urgeWithdraw ?? this.urgeWithdraw,
      urgeAvoid: urgeAvoid ?? this.urgeAvoid,
      urgeRuminate: urgeRuminate ?? this.urgeRuminate,
      urgeSnap: urgeSnap ?? this.urgeSnap,
      skillsPracticed: skillsPracticed ?? this.skillsPracticed,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (cardDate.present) {
      map['card_date'] = Variable<String>(cardDate.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (anxiety.present) {
      map['anxiety'] = Variable<int>(anxiety.value);
    }
    if (anger.present) {
      map['anger'] = Variable<int>(anger.value);
    }
    if (sadness.present) {
      map['sadness'] = Variable<int>(sadness.value);
    }
    if (shame.present) {
      map['shame'] = Variable<int>(shame.value);
    }
    if (joy.present) {
      map['joy'] = Variable<int>(joy.value);
    }
    if (urgeWithdraw.present) {
      map['urge_withdraw'] = Variable<int>(urgeWithdraw.value);
    }
    if (urgeAvoid.present) {
      map['urge_avoid'] = Variable<int>(urgeAvoid.value);
    }
    if (urgeRuminate.present) {
      map['urge_ruminate'] = Variable<int>(urgeRuminate.value);
    }
    if (urgeSnap.present) {
      map['urge_snap'] = Variable<int>(urgeSnap.value);
    }
    if (skillsPracticed.present) {
      map['skills_practiced'] = Variable<String>(
        $DiaryCardsTable.$converterskillsPracticed.toSql(skillsPracticed.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiaryCardsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('cardDate: $cardDate, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('anxiety: $anxiety, ')
          ..write('anger: $anger, ')
          ..write('sadness: $sadness, ')
          ..write('shame: $shame, ')
          ..write('joy: $joy, ')
          ..write('urgeWithdraw: $urgeWithdraw, ')
          ..write('urgeAvoid: $urgeAvoid, ')
          ..write('urgeRuminate: $urgeRuminate, ')
          ..write('urgeSnap: $urgeSnap, ')
          ..write('skillsPracticed: $skillsPracticed, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $CustomSkillsTable extends CustomSkills
    with TableInfo<$CustomSkillsTable, CustomSkill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomSkillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateRecordUuid,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: currentUtcEpochMs,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _whenToUseMeta = const VerificationMeta(
    'whenToUse',
  );
  @override
  late final GeneratedColumn<String> whenToUse = GeneratedColumn<String>(
    'when_to_use',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> steps =
      GeneratedColumn<String>(
        'steps',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($CustomSkillsTable.$convertersteps);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    updatedAt,
    title,
    category,
    summary,
    whenToUse,
    steps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_skills';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomSkill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('when_to_use')) {
      context.handle(
        _whenToUseMeta,
        whenToUse.isAcceptableOrUnknown(data['when_to_use']!, _whenToUseMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomSkill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomSkill(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      whenToUse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}when_to_use'],
      )!,
      steps: $CustomSkillsTable.$convertersteps.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}steps'],
        )!,
      ),
    );
  }

  @override
  $CustomSkillsTable createAlias(String alias) {
    return $CustomSkillsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertersteps =
      const StringListConverter();
}

class CustomSkill extends DataClass implements Insertable<CustomSkill> {
  final int id;
  final String uuid;
  final int updatedAt;
  final String title;
  final String category;
  final String summary;
  final String whenToUse;
  final List<String> steps;
  const CustomSkill({
    required this.id,
    required this.uuid,
    required this.updatedAt,
    required this.title,
    required this.category,
    required this.summary,
    required this.whenToUse,
    required this.steps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<int>(updatedAt);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['summary'] = Variable<String>(summary);
    map['when_to_use'] = Variable<String>(whenToUse);
    {
      map['steps'] = Variable<String>(
        $CustomSkillsTable.$convertersteps.toSql(steps),
      );
    }
    return map;
  }

  CustomSkillsCompanion toCompanion(bool nullToAbsent) {
    return CustomSkillsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      title: Value(title),
      category: Value(category),
      summary: Value(summary),
      whenToUse: Value(whenToUse),
      steps: Value(steps),
    );
  }

  factory CustomSkill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomSkill(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      summary: serializer.fromJson<String>(json['summary']),
      whenToUse: serializer.fromJson<String>(json['whenToUse']),
      steps: serializer.fromJson<List<String>>(json['steps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'summary': serializer.toJson<String>(summary),
      'whenToUse': serializer.toJson<String>(whenToUse),
      'steps': serializer.toJson<List<String>>(steps),
    };
  }

  CustomSkill copyWith({
    int? id,
    String? uuid,
    int? updatedAt,
    String? title,
    String? category,
    String? summary,
    String? whenToUse,
    List<String>? steps,
  }) => CustomSkill(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    title: title ?? this.title,
    category: category ?? this.category,
    summary: summary ?? this.summary,
    whenToUse: whenToUse ?? this.whenToUse,
    steps: steps ?? this.steps,
  );
  CustomSkill copyWithCompanion(CustomSkillsCompanion data) {
    return CustomSkill(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      summary: data.summary.present ? data.summary.value : this.summary,
      whenToUse: data.whenToUse.present ? data.whenToUse.value : this.whenToUse,
      steps: data.steps.present ? data.steps.value : this.steps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomSkill(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('summary: $summary, ')
          ..write('whenToUse: $whenToUse, ')
          ..write('steps: $steps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    updatedAt,
    title,
    category,
    summary,
    whenToUse,
    steps,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomSkill &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.title == this.title &&
          other.category == this.category &&
          other.summary == this.summary &&
          other.whenToUse == this.whenToUse &&
          other.steps == this.steps);
}

class CustomSkillsCompanion extends UpdateCompanion<CustomSkill> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> updatedAt;
  final Value<String> title;
  final Value<String> category;
  final Value<String> summary;
  final Value<String> whenToUse;
  final Value<List<String>> steps;
  const CustomSkillsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.summary = const Value.absent(),
    this.whenToUse = const Value.absent(),
    this.steps = const Value.absent(),
  });
  CustomSkillsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String title,
    required String category,
    required String summary,
    this.whenToUse = const Value.absent(),
    this.steps = const Value.absent(),
  }) : title = Value(title),
       category = Value(category),
       summary = Value(summary);
  static Insertable<CustomSkill> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? updatedAt,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? summary,
    Expression<String>? whenToUse,
    Expression<String>? steps,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (summary != null) 'summary': summary,
      if (whenToUse != null) 'when_to_use': whenToUse,
      if (steps != null) 'steps': steps,
    });
  }

  CustomSkillsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? updatedAt,
    Value<String>? title,
    Value<String>? category,
    Value<String>? summary,
    Value<String>? whenToUse,
    Value<List<String>>? steps,
  }) {
    return CustomSkillsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      title: title ?? this.title,
      category: category ?? this.category,
      summary: summary ?? this.summary,
      whenToUse: whenToUse ?? this.whenToUse,
      steps: steps ?? this.steps,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (whenToUse.present) {
      map['when_to_use'] = Variable<String>(whenToUse.value);
    }
    if (steps.present) {
      map['steps'] = Variable<String>(
        $CustomSkillsTable.$convertersteps.toSql(steps.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomSkillsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('summary: $summary, ')
          ..write('whenToUse: $whenToUse, ')
          ..write('steps: $steps')
          ..write(')'))
        .toString();
  }
}

class $PinnedSkillsTable extends PinnedSkills
    with TableInfo<$PinnedSkillsTable, PinnedSkill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PinnedSkillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateRecordUuid,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: currentUtcEpochMs,
  );
  static const VerificationMeta _skillRefMeta = const VerificationMeta(
    'skillRef',
  );
  @override
  late final GeneratedColumn<String> skillRef = GeneratedColumn<String>(
    'skill_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    updatedAt,
    skillRef,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pinned_skills';
  @override
  VerificationContext validateIntegrity(
    Insertable<PinnedSkill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('skill_ref')) {
      context.handle(
        _skillRefMeta,
        skillRef.isAcceptableOrUnknown(data['skill_ref']!, _skillRefMeta),
      );
    } else if (isInserting) {
      context.missing(_skillRefMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PinnedSkill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PinnedSkill(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      skillRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_ref'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $PinnedSkillsTable createAlias(String alias) {
    return $PinnedSkillsTable(attachedDatabase, alias);
  }
}

class PinnedSkill extends DataClass implements Insertable<PinnedSkill> {
  final int id;
  final String uuid;
  final int updatedAt;
  final String skillRef;
  final int sortOrder;
  const PinnedSkill({
    required this.id,
    required this.uuid,
    required this.updatedAt,
    required this.skillRef,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['updated_at'] = Variable<int>(updatedAt);
    map['skill_ref'] = Variable<String>(skillRef);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  PinnedSkillsCompanion toCompanion(bool nullToAbsent) {
    return PinnedSkillsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      updatedAt: Value(updatedAt),
      skillRef: Value(skillRef),
      sortOrder: Value(sortOrder),
    );
  }

  factory PinnedSkill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PinnedSkill(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      skillRef: serializer.fromJson<String>(json['skillRef']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'skillRef': serializer.toJson<String>(skillRef),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  PinnedSkill copyWith({
    int? id,
    String? uuid,
    int? updatedAt,
    String? skillRef,
    int? sortOrder,
  }) => PinnedSkill(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    skillRef: skillRef ?? this.skillRef,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  PinnedSkill copyWithCompanion(PinnedSkillsCompanion data) {
    return PinnedSkill(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      skillRef: data.skillRef.present ? data.skillRef.value : this.skillRef,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PinnedSkill(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('skillRef: $skillRef, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uuid, updatedAt, skillRef, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PinnedSkill &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.updatedAt == this.updatedAt &&
          other.skillRef == this.skillRef &&
          other.sortOrder == this.sortOrder);
}

class PinnedSkillsCompanion extends UpdateCompanion<PinnedSkill> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> updatedAt;
  final Value<String> skillRef;
  final Value<int> sortOrder;
  const PinnedSkillsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.skillRef = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  PinnedSkillsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String skillRef,
    this.sortOrder = const Value.absent(),
  }) : skillRef = Value(skillRef);
  static Insertable<PinnedSkill> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? updatedAt,
    Expression<String>? skillRef,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (skillRef != null) 'skill_ref': skillRef,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  PinnedSkillsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? updatedAt,
    Value<String>? skillRef,
    Value<int>? sortOrder,
  }) {
    return PinnedSkillsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      skillRef: skillRef ?? this.skillRef,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (skillRef.present) {
      map['skill_ref'] = Variable<String>(skillRef.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PinnedSkillsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('skillRef: $skillRef, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DiaryEntriesTable diaryEntries = $DiaryEntriesTable(this);
  late final $ThoughtRecordsTable thoughtRecords = $ThoughtRecordsTable(this);
  late final $SafetyPlanItemsTable safetyPlanItems = $SafetyPlanItemsTable(
    this,
  );
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $SkillSessionLogsTable skillSessionLogs = $SkillSessionLogsTable(
    this,
  );
  late final $DiaryCardsTable diaryCards = $DiaryCardsTable(this);
  late final $CustomSkillsTable customSkills = $CustomSkillsTable(this);
  late final $PinnedSkillsTable pinnedSkills = $PinnedSkillsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    diaryEntries,
    thoughtRecords,
    safetyPlanItems,
    appMeta,
    skillSessionLogs,
    diaryCards,
    customSkills,
    pinnedSkills,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$DiaryEntriesTableCreateCompanionBuilder =
    DiaryEntriesCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<DateTime> entryDate,
      Value<int> anxiety,
      Value<int> anger,
      Value<int> sadness,
      Value<int> calm,
      Value<List<String>> skillsUsed,
      Value<String?> notes,
    });
typedef $$DiaryEntriesTableUpdateCompanionBuilder =
    DiaryEntriesCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<DateTime> entryDate,
      Value<int> anxiety,
      Value<int> anger,
      Value<int> sadness,
      Value<int> calm,
      Value<List<String>> skillsUsed,
      Value<String?> notes,
    });

class $$DiaryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DiaryEntriesTable> {
  $$DiaryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get entryDate => $composableBuilder(
    column: $table.entryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anxiety => $composableBuilder(
    column: $table.anxiety,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anger => $composableBuilder(
    column: $table.anger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sadness => $composableBuilder(
    column: $table.sadness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calm => $composableBuilder(
    column: $table.calm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get skillsUsed => $composableBuilder(
    column: $table.skillsUsed,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DiaryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DiaryEntriesTable> {
  $$DiaryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get entryDate => $composableBuilder(
    column: $table.entryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anxiety => $composableBuilder(
    column: $table.anxiety,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anger => $composableBuilder(
    column: $table.anger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sadness => $composableBuilder(
    column: $table.sadness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calm => $composableBuilder(
    column: $table.calm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillsUsed => $composableBuilder(
    column: $table.skillsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiaryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiaryEntriesTable> {
  $$DiaryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get entryDate =>
      $composableBuilder(column: $table.entryDate, builder: (column) => column);

  GeneratedColumn<int> get anxiety =>
      $composableBuilder(column: $table.anxiety, builder: (column) => column);

  GeneratedColumn<int> get anger =>
      $composableBuilder(column: $table.anger, builder: (column) => column);

  GeneratedColumn<int> get sadness =>
      $composableBuilder(column: $table.sadness, builder: (column) => column);

  GeneratedColumn<int> get calm =>
      $composableBuilder(column: $table.calm, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get skillsUsed =>
      $composableBuilder(
        column: $table.skillsUsed,
        builder: (column) => column,
      );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$DiaryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiaryEntriesTable,
          DiaryEntry,
          $$DiaryEntriesTableFilterComposer,
          $$DiaryEntriesTableOrderingComposer,
          $$DiaryEntriesTableAnnotationComposer,
          $$DiaryEntriesTableCreateCompanionBuilder,
          $$DiaryEntriesTableUpdateCompanionBuilder,
          (
            DiaryEntry,
            BaseReferences<_$AppDatabase, $DiaryEntriesTable, DiaryEntry>,
          ),
          DiaryEntry,
          PrefetchHooks Function()
        > {
  $$DiaryEntriesTableTableManager(_$AppDatabase db, $DiaryEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiaryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiaryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiaryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<DateTime> entryDate = const Value.absent(),
                Value<int> anxiety = const Value.absent(),
                Value<int> anger = const Value.absent(),
                Value<int> sadness = const Value.absent(),
                Value<int> calm = const Value.absent(),
                Value<List<String>> skillsUsed = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => DiaryEntriesCompanion(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                entryDate: entryDate,
                anxiety: anxiety,
                anger: anger,
                sadness: sadness,
                calm: calm,
                skillsUsed: skillsUsed,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<DateTime> entryDate = const Value.absent(),
                Value<int> anxiety = const Value.absent(),
                Value<int> anger = const Value.absent(),
                Value<int> sadness = const Value.absent(),
                Value<int> calm = const Value.absent(),
                Value<List<String>> skillsUsed = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => DiaryEntriesCompanion.insert(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                entryDate: entryDate,
                anxiety: anxiety,
                anger: anger,
                sadness: sadness,
                calm: calm,
                skillsUsed: skillsUsed,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DiaryEntriesTable, DiaryEntry>(table),
                  BaseReferences<_$AppDatabase, $DiaryEntriesTable, DiaryEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DiaryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiaryEntriesTable,
      DiaryEntry,
      $$DiaryEntriesTableFilterComposer,
      $$DiaryEntriesTableOrderingComposer,
      $$DiaryEntriesTableAnnotationComposer,
      $$DiaryEntriesTableCreateCompanionBuilder,
      $$DiaryEntriesTableUpdateCompanionBuilder,
      (
        DiaryEntry,
        BaseReferences<_$AppDatabase, $DiaryEntriesTable, DiaryEntry>,
      ),
      DiaryEntry,
      PrefetchHooks Function()
    >;
typedef $$ThoughtRecordsTableCreateCompanionBuilder =
    ThoughtRecordsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<DateTime> createdAt,
      required String triggerSituation,
      required String automaticThought,
      Value<List<String>> distortions,
      required String balancedAlternative,
      Value<int?> intensityBefore,
      Value<int?> intensityAfter,
      Value<int?> sudsBefore,
      Value<int?> sudsAfter,
    });
typedef $$ThoughtRecordsTableUpdateCompanionBuilder =
    ThoughtRecordsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<DateTime> createdAt,
      Value<String> triggerSituation,
      Value<String> automaticThought,
      Value<List<String>> distortions,
      Value<String> balancedAlternative,
      Value<int?> intensityBefore,
      Value<int?> intensityAfter,
      Value<int?> sudsBefore,
      Value<int?> sudsAfter,
    });

class $$ThoughtRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ThoughtRecordsTable> {
  $$ThoughtRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerSituation => $composableBuilder(
    column: $table.triggerSituation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get automaticThought => $composableBuilder(
    column: $table.automaticThought,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get distortions => $composableBuilder(
    column: $table.distortions,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get balancedAlternative => $composableBuilder(
    column: $table.balancedAlternative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intensityBefore => $composableBuilder(
    column: $table.intensityBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intensityAfter => $composableBuilder(
    column: $table.intensityAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sudsBefore => $composableBuilder(
    column: $table.sudsBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sudsAfter => $composableBuilder(
    column: $table.sudsAfter,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ThoughtRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ThoughtRecordsTable> {
  $$ThoughtRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerSituation => $composableBuilder(
    column: $table.triggerSituation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get automaticThought => $composableBuilder(
    column: $table.automaticThought,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distortions => $composableBuilder(
    column: $table.distortions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get balancedAlternative => $composableBuilder(
    column: $table.balancedAlternative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intensityBefore => $composableBuilder(
    column: $table.intensityBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intensityAfter => $composableBuilder(
    column: $table.intensityAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sudsBefore => $composableBuilder(
    column: $table.sudsBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sudsAfter => $composableBuilder(
    column: $table.sudsAfter,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ThoughtRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThoughtRecordsTable> {
  $$ThoughtRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get triggerSituation => $composableBuilder(
    column: $table.triggerSituation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get automaticThought => $composableBuilder(
    column: $table.automaticThought,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>, String> get distortions =>
      $composableBuilder(
        column: $table.distortions,
        builder: (column) => column,
      );

  GeneratedColumn<String> get balancedAlternative => $composableBuilder(
    column: $table.balancedAlternative,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intensityBefore => $composableBuilder(
    column: $table.intensityBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intensityAfter => $composableBuilder(
    column: $table.intensityAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sudsBefore => $composableBuilder(
    column: $table.sudsBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sudsAfter =>
      $composableBuilder(column: $table.sudsAfter, builder: (column) => column);
}

class $$ThoughtRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThoughtRecordsTable,
          ThoughtRecord,
          $$ThoughtRecordsTableFilterComposer,
          $$ThoughtRecordsTableOrderingComposer,
          $$ThoughtRecordsTableAnnotationComposer,
          $$ThoughtRecordsTableCreateCompanionBuilder,
          $$ThoughtRecordsTableUpdateCompanionBuilder,
          (
            ThoughtRecord,
            BaseReferences<_$AppDatabase, $ThoughtRecordsTable, ThoughtRecord>,
          ),
          ThoughtRecord,
          PrefetchHooks Function()
        > {
  $$ThoughtRecordsTableTableManager(
    _$AppDatabase db,
    $ThoughtRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThoughtRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThoughtRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThoughtRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> triggerSituation = const Value.absent(),
                Value<String> automaticThought = const Value.absent(),
                Value<List<String>> distortions = const Value.absent(),
                Value<String> balancedAlternative = const Value.absent(),
                Value<int?> intensityBefore = const Value.absent(),
                Value<int?> intensityAfter = const Value.absent(),
                Value<int?> sudsBefore = const Value.absent(),
                Value<int?> sudsAfter = const Value.absent(),
              }) => ThoughtRecordsCompanion(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                createdAt: createdAt,
                triggerSituation: triggerSituation,
                automaticThought: automaticThought,
                distortions: distortions,
                balancedAlternative: balancedAlternative,
                intensityBefore: intensityBefore,
                intensityAfter: intensityAfter,
                sudsBefore: sudsBefore,
                sudsAfter: sudsAfter,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                required String triggerSituation,
                required String automaticThought,
                Value<List<String>> distortions = const Value.absent(),
                required String balancedAlternative,
                Value<int?> intensityBefore = const Value.absent(),
                Value<int?> intensityAfter = const Value.absent(),
                Value<int?> sudsBefore = const Value.absent(),
                Value<int?> sudsAfter = const Value.absent(),
              }) => ThoughtRecordsCompanion.insert(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                createdAt: createdAt,
                triggerSituation: triggerSituation,
                automaticThought: automaticThought,
                distortions: distortions,
                balancedAlternative: balancedAlternative,
                intensityBefore: intensityBefore,
                intensityAfter: intensityAfter,
                sudsBefore: sudsBefore,
                sudsAfter: sudsAfter,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ThoughtRecordsTable, ThoughtRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ThoughtRecordsTable,
                    ThoughtRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ThoughtRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThoughtRecordsTable,
      ThoughtRecord,
      $$ThoughtRecordsTableFilterComposer,
      $$ThoughtRecordsTableOrderingComposer,
      $$ThoughtRecordsTableAnnotationComposer,
      $$ThoughtRecordsTableCreateCompanionBuilder,
      $$ThoughtRecordsTableUpdateCompanionBuilder,
      (
        ThoughtRecord,
        BaseReferences<_$AppDatabase, $ThoughtRecordsTable, ThoughtRecord>,
      ),
      ThoughtRecord,
      PrefetchHooks Function()
    >;
typedef $$SafetyPlanItemsTableCreateCompanionBuilder =
    SafetyPlanItemsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      required String category,
      required String title,
      Value<String?> details,
      Value<String?> phone,
      Value<int> sortOrder,
    });
typedef $$SafetyPlanItemsTableUpdateCompanionBuilder =
    SafetyPlanItemsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<String> category,
      Value<String> title,
      Value<String?> details,
      Value<String?> phone,
      Value<int> sortOrder,
    });

class $$SafetyPlanItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SafetyPlanItemsTable> {
  $$SafetyPlanItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SafetyPlanItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SafetyPlanItemsTable> {
  $$SafetyPlanItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SafetyPlanItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SafetyPlanItemsTable> {
  $$SafetyPlanItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$SafetyPlanItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SafetyPlanItemsTable,
          SafetyPlanItem,
          $$SafetyPlanItemsTableFilterComposer,
          $$SafetyPlanItemsTableOrderingComposer,
          $$SafetyPlanItemsTableAnnotationComposer,
          $$SafetyPlanItemsTableCreateCompanionBuilder,
          $$SafetyPlanItemsTableUpdateCompanionBuilder,
          (
            SafetyPlanItem,
            BaseReferences<
              _$AppDatabase,
              $SafetyPlanItemsTable,
              SafetyPlanItem
            >,
          ),
          SafetyPlanItem,
          PrefetchHooks Function()
        > {
  $$SafetyPlanItemsTableTableManager(
    _$AppDatabase db,
    $SafetyPlanItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SafetyPlanItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SafetyPlanItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SafetyPlanItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => SafetyPlanItemsCompanion(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                category: category,
                title: title,
                details: details,
                phone: phone,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                required String category,
                required String title,
                Value<String?> details = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => SafetyPlanItemsCompanion.insert(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                category: category,
                title: title,
                details: details,
                phone: phone,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SafetyPlanItemsTable, SafetyPlanItem>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SafetyPlanItemsTable,
                    SafetyPlanItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SafetyPlanItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SafetyPlanItemsTable,
      SafetyPlanItem,
      $$SafetyPlanItemsTableFilterComposer,
      $$SafetyPlanItemsTableOrderingComposer,
      $$SafetyPlanItemsTableAnnotationComposer,
      $$SafetyPlanItemsTableCreateCompanionBuilder,
      $$SafetyPlanItemsTableUpdateCompanionBuilder,
      (
        SafetyPlanItem,
        BaseReferences<_$AppDatabase, $SafetyPlanItemsTable, SafetyPlanItem>,
      ),
      SafetyPlanItem,
      PrefetchHooks Function()
    >;
typedef $$AppMetaTableCreateCompanionBuilder =
    AppMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppMetaTableUpdateCompanionBuilder =
    AppMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) =>
                  AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppMetaTable, AppMetaData>(table),
                  BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;
typedef $$SkillSessionLogsTableCreateCompanionBuilder =
    SkillSessionLogsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<DateTime> completedAt,
      required String skillId,
      required String skillTitle,
      required String source,
      Value<int?> sudsBefore,
      Value<int?> sudsAfter,
      Value<int?> durationSeconds,
      Value<String?> notes,
    });
typedef $$SkillSessionLogsTableUpdateCompanionBuilder =
    SkillSessionLogsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<DateTime> completedAt,
      Value<String> skillId,
      Value<String> skillTitle,
      Value<String> source,
      Value<int?> sudsBefore,
      Value<int?> sudsAfter,
      Value<int?> durationSeconds,
      Value<String?> notes,
    });

class $$SkillSessionLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SkillSessionLogsTable> {
  $$SkillSessionLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillTitle => $composableBuilder(
    column: $table.skillTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sudsBefore => $composableBuilder(
    column: $table.sudsBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sudsAfter => $composableBuilder(
    column: $table.sudsAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SkillSessionLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SkillSessionLogsTable> {
  $$SkillSessionLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillTitle => $composableBuilder(
    column: $table.skillTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sudsBefore => $composableBuilder(
    column: $table.sudsBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sudsAfter => $composableBuilder(
    column: $table.sudsAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SkillSessionLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SkillSessionLogsTable> {
  $$SkillSessionLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<String> get skillTitle => $composableBuilder(
    column: $table.skillTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get sudsBefore => $composableBuilder(
    column: $table.sudsBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sudsAfter =>
      $composableBuilder(column: $table.sudsAfter, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$SkillSessionLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SkillSessionLogsTable,
          SkillSessionLog,
          $$SkillSessionLogsTableFilterComposer,
          $$SkillSessionLogsTableOrderingComposer,
          $$SkillSessionLogsTableAnnotationComposer,
          $$SkillSessionLogsTableCreateCompanionBuilder,
          $$SkillSessionLogsTableUpdateCompanionBuilder,
          (
            SkillSessionLog,
            BaseReferences<
              _$AppDatabase,
              $SkillSessionLogsTable,
              SkillSessionLog
            >,
          ),
          SkillSessionLog,
          PrefetchHooks Function()
        > {
  $$SkillSessionLogsTableTableManager(
    _$AppDatabase db,
    $SkillSessionLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SkillSessionLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SkillSessionLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SkillSessionLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<String> skillId = const Value.absent(),
                Value<String> skillTitle = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> sudsBefore = const Value.absent(),
                Value<int?> sudsAfter = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => SkillSessionLogsCompanion(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                completedAt: completedAt,
                skillId: skillId,
                skillTitle: skillTitle,
                source: source,
                sudsBefore: sudsBefore,
                sudsAfter: sudsAfter,
                durationSeconds: durationSeconds,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                required String skillId,
                required String skillTitle,
                required String source,
                Value<int?> sudsBefore = const Value.absent(),
                Value<int?> sudsAfter = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => SkillSessionLogsCompanion.insert(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                completedAt: completedAt,
                skillId: skillId,
                skillTitle: skillTitle,
                source: source,
                sudsBefore: sudsBefore,
                sudsAfter: sudsAfter,
                durationSeconds: durationSeconds,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SkillSessionLogsTable, SkillSessionLog>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SkillSessionLogsTable,
                    SkillSessionLog
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SkillSessionLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SkillSessionLogsTable,
      SkillSessionLog,
      $$SkillSessionLogsTableFilterComposer,
      $$SkillSessionLogsTableOrderingComposer,
      $$SkillSessionLogsTableAnnotationComposer,
      $$SkillSessionLogsTableCreateCompanionBuilder,
      $$SkillSessionLogsTableUpdateCompanionBuilder,
      (
        SkillSessionLog,
        BaseReferences<_$AppDatabase, $SkillSessionLogsTable, SkillSessionLog>,
      ),
      SkillSessionLog,
      PrefetchHooks Function()
    >;
typedef $$DiaryCardsTableCreateCompanionBuilder =
    DiaryCardsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      required String cardDate,
      Value<double> sleepHours,
      Value<int> anxiety,
      Value<int> anger,
      Value<int> sadness,
      Value<int> shame,
      Value<int> joy,
      Value<int> urgeWithdraw,
      Value<int> urgeAvoid,
      Value<int> urgeRuminate,
      Value<int> urgeSnap,
      Value<List<String>> skillsPracticed,
      Value<String?> notes,
    });
typedef $$DiaryCardsTableUpdateCompanionBuilder =
    DiaryCardsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<String> cardDate,
      Value<double> sleepHours,
      Value<int> anxiety,
      Value<int> anger,
      Value<int> sadness,
      Value<int> shame,
      Value<int> joy,
      Value<int> urgeWithdraw,
      Value<int> urgeAvoid,
      Value<int> urgeRuminate,
      Value<int> urgeSnap,
      Value<List<String>> skillsPracticed,
      Value<String?> notes,
    });

class $$DiaryCardsTableFilterComposer
    extends Composer<_$AppDatabase, $DiaryCardsTable> {
  $$DiaryCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardDate => $composableBuilder(
    column: $table.cardDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anxiety => $composableBuilder(
    column: $table.anxiety,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anger => $composableBuilder(
    column: $table.anger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sadness => $composableBuilder(
    column: $table.sadness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shame => $composableBuilder(
    column: $table.shame,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get joy => $composableBuilder(
    column: $table.joy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgeWithdraw => $composableBuilder(
    column: $table.urgeWithdraw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgeAvoid => $composableBuilder(
    column: $table.urgeAvoid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgeRuminate => $composableBuilder(
    column: $table.urgeRuminate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgeSnap => $composableBuilder(
    column: $table.urgeSnap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get skillsPracticed => $composableBuilder(
    column: $table.skillsPracticed,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DiaryCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $DiaryCardsTable> {
  $$DiaryCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardDate => $composableBuilder(
    column: $table.cardDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anxiety => $composableBuilder(
    column: $table.anxiety,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anger => $composableBuilder(
    column: $table.anger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sadness => $composableBuilder(
    column: $table.sadness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shame => $composableBuilder(
    column: $table.shame,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get joy => $composableBuilder(
    column: $table.joy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgeWithdraw => $composableBuilder(
    column: $table.urgeWithdraw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgeAvoid => $composableBuilder(
    column: $table.urgeAvoid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgeRuminate => $composableBuilder(
    column: $table.urgeRuminate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgeSnap => $composableBuilder(
    column: $table.urgeSnap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillsPracticed => $composableBuilder(
    column: $table.skillsPracticed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiaryCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiaryCardsTable> {
  $$DiaryCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get cardDate =>
      $composableBuilder(column: $table.cardDate, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
    column: $table.sleepHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get anxiety =>
      $composableBuilder(column: $table.anxiety, builder: (column) => column);

  GeneratedColumn<int> get anger =>
      $composableBuilder(column: $table.anger, builder: (column) => column);

  GeneratedColumn<int> get sadness =>
      $composableBuilder(column: $table.sadness, builder: (column) => column);

  GeneratedColumn<int> get shame =>
      $composableBuilder(column: $table.shame, builder: (column) => column);

  GeneratedColumn<int> get joy =>
      $composableBuilder(column: $table.joy, builder: (column) => column);

  GeneratedColumn<int> get urgeWithdraw => $composableBuilder(
    column: $table.urgeWithdraw,
    builder: (column) => column,
  );

  GeneratedColumn<int> get urgeAvoid =>
      $composableBuilder(column: $table.urgeAvoid, builder: (column) => column);

  GeneratedColumn<int> get urgeRuminate => $composableBuilder(
    column: $table.urgeRuminate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get urgeSnap =>
      $composableBuilder(column: $table.urgeSnap, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get skillsPracticed =>
      $composableBuilder(
        column: $table.skillsPracticed,
        builder: (column) => column,
      );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$DiaryCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiaryCardsTable,
          DiaryCard,
          $$DiaryCardsTableFilterComposer,
          $$DiaryCardsTableOrderingComposer,
          $$DiaryCardsTableAnnotationComposer,
          $$DiaryCardsTableCreateCompanionBuilder,
          $$DiaryCardsTableUpdateCompanionBuilder,
          (
            DiaryCard,
            BaseReferences<_$AppDatabase, $DiaryCardsTable, DiaryCard>,
          ),
          DiaryCard,
          PrefetchHooks Function()
        > {
  $$DiaryCardsTableTableManager(_$AppDatabase db, $DiaryCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiaryCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiaryCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiaryCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> cardDate = const Value.absent(),
                Value<double> sleepHours = const Value.absent(),
                Value<int> anxiety = const Value.absent(),
                Value<int> anger = const Value.absent(),
                Value<int> sadness = const Value.absent(),
                Value<int> shame = const Value.absent(),
                Value<int> joy = const Value.absent(),
                Value<int> urgeWithdraw = const Value.absent(),
                Value<int> urgeAvoid = const Value.absent(),
                Value<int> urgeRuminate = const Value.absent(),
                Value<int> urgeSnap = const Value.absent(),
                Value<List<String>> skillsPracticed = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => DiaryCardsCompanion(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                cardDate: cardDate,
                sleepHours: sleepHours,
                anxiety: anxiety,
                anger: anger,
                sadness: sadness,
                shame: shame,
                joy: joy,
                urgeWithdraw: urgeWithdraw,
                urgeAvoid: urgeAvoid,
                urgeRuminate: urgeRuminate,
                urgeSnap: urgeSnap,
                skillsPracticed: skillsPracticed,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                required String cardDate,
                Value<double> sleepHours = const Value.absent(),
                Value<int> anxiety = const Value.absent(),
                Value<int> anger = const Value.absent(),
                Value<int> sadness = const Value.absent(),
                Value<int> shame = const Value.absent(),
                Value<int> joy = const Value.absent(),
                Value<int> urgeWithdraw = const Value.absent(),
                Value<int> urgeAvoid = const Value.absent(),
                Value<int> urgeRuminate = const Value.absent(),
                Value<int> urgeSnap = const Value.absent(),
                Value<List<String>> skillsPracticed = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => DiaryCardsCompanion.insert(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                cardDate: cardDate,
                sleepHours: sleepHours,
                anxiety: anxiety,
                anger: anger,
                sadness: sadness,
                shame: shame,
                joy: joy,
                urgeWithdraw: urgeWithdraw,
                urgeAvoid: urgeAvoid,
                urgeRuminate: urgeRuminate,
                urgeSnap: urgeSnap,
                skillsPracticed: skillsPracticed,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DiaryCardsTable, DiaryCard>(table),
                  BaseReferences<_$AppDatabase, $DiaryCardsTable, DiaryCard>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DiaryCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiaryCardsTable,
      DiaryCard,
      $$DiaryCardsTableFilterComposer,
      $$DiaryCardsTableOrderingComposer,
      $$DiaryCardsTableAnnotationComposer,
      $$DiaryCardsTableCreateCompanionBuilder,
      $$DiaryCardsTableUpdateCompanionBuilder,
      (DiaryCard, BaseReferences<_$AppDatabase, $DiaryCardsTable, DiaryCard>),
      DiaryCard,
      PrefetchHooks Function()
    >;
typedef $$CustomSkillsTableCreateCompanionBuilder =
    CustomSkillsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      required String title,
      required String category,
      required String summary,
      Value<String> whenToUse,
      Value<List<String>> steps,
    });
typedef $$CustomSkillsTableUpdateCompanionBuilder =
    CustomSkillsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<String> title,
      Value<String> category,
      Value<String> summary,
      Value<String> whenToUse,
      Value<List<String>> steps,
    });

class $$CustomSkillsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomSkillsTable> {
  $$CustomSkillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whenToUse => $composableBuilder(
    column: $table.whenToUse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$CustomSkillsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomSkillsTable> {
  $$CustomSkillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whenToUse => $composableBuilder(
    column: $table.whenToUse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomSkillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomSkillsTable> {
  $$CustomSkillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get whenToUse =>
      $composableBuilder(column: $table.whenToUse, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);
}

class $$CustomSkillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomSkillsTable,
          CustomSkill,
          $$CustomSkillsTableFilterComposer,
          $$CustomSkillsTableOrderingComposer,
          $$CustomSkillsTableAnnotationComposer,
          $$CustomSkillsTableCreateCompanionBuilder,
          $$CustomSkillsTableUpdateCompanionBuilder,
          (
            CustomSkill,
            BaseReferences<_$AppDatabase, $CustomSkillsTable, CustomSkill>,
          ),
          CustomSkill,
          PrefetchHooks Function()
        > {
  $$CustomSkillsTableTableManager(_$AppDatabase db, $CustomSkillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomSkillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomSkillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomSkillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> whenToUse = const Value.absent(),
                Value<List<String>> steps = const Value.absent(),
              }) => CustomSkillsCompanion(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                title: title,
                category: category,
                summary: summary,
                whenToUse: whenToUse,
                steps: steps,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                required String title,
                required String category,
                required String summary,
                Value<String> whenToUse = const Value.absent(),
                Value<List<String>> steps = const Value.absent(),
              }) => CustomSkillsCompanion.insert(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                title: title,
                category: category,
                summary: summary,
                whenToUse: whenToUse,
                steps: steps,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomSkillsTable, CustomSkill>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomSkillsTable,
                    CustomSkill
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomSkillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomSkillsTable,
      CustomSkill,
      $$CustomSkillsTableFilterComposer,
      $$CustomSkillsTableOrderingComposer,
      $$CustomSkillsTableAnnotationComposer,
      $$CustomSkillsTableCreateCompanionBuilder,
      $$CustomSkillsTableUpdateCompanionBuilder,
      (
        CustomSkill,
        BaseReferences<_$AppDatabase, $CustomSkillsTable, CustomSkill>,
      ),
      CustomSkill,
      PrefetchHooks Function()
    >;
typedef $$PinnedSkillsTableCreateCompanionBuilder =
    PinnedSkillsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      required String skillRef,
      Value<int> sortOrder,
    });
typedef $$PinnedSkillsTableUpdateCompanionBuilder =
    PinnedSkillsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> updatedAt,
      Value<String> skillRef,
      Value<int> sortOrder,
    });

class $$PinnedSkillsTableFilterComposer
    extends Composer<_$AppDatabase, $PinnedSkillsTable> {
  $$PinnedSkillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillRef => $composableBuilder(
    column: $table.skillRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PinnedSkillsTableOrderingComposer
    extends Composer<_$AppDatabase, $PinnedSkillsTable> {
  $$PinnedSkillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillRef => $composableBuilder(
    column: $table.skillRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PinnedSkillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PinnedSkillsTable> {
  $$PinnedSkillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get skillRef =>
      $composableBuilder(column: $table.skillRef, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$PinnedSkillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PinnedSkillsTable,
          PinnedSkill,
          $$PinnedSkillsTableFilterComposer,
          $$PinnedSkillsTableOrderingComposer,
          $$PinnedSkillsTableAnnotationComposer,
          $$PinnedSkillsTableCreateCompanionBuilder,
          $$PinnedSkillsTableUpdateCompanionBuilder,
          (
            PinnedSkill,
            BaseReferences<_$AppDatabase, $PinnedSkillsTable, PinnedSkill>,
          ),
          PinnedSkill,
          PrefetchHooks Function()
        > {
  $$PinnedSkillsTableTableManager(_$AppDatabase db, $PinnedSkillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PinnedSkillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PinnedSkillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PinnedSkillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> skillRef = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
              }) => PinnedSkillsCompanion(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                skillRef: skillRef,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                required String skillRef,
                Value<int> sortOrder = const Value.absent(),
              }) => PinnedSkillsCompanion.insert(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                skillRef: skillRef,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PinnedSkillsTable, PinnedSkill>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PinnedSkillsTable,
                    PinnedSkill
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PinnedSkillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PinnedSkillsTable,
      PinnedSkill,
      $$PinnedSkillsTableFilterComposer,
      $$PinnedSkillsTableOrderingComposer,
      $$PinnedSkillsTableAnnotationComposer,
      $$PinnedSkillsTableCreateCompanionBuilder,
      $$PinnedSkillsTableUpdateCompanionBuilder,
      (
        PinnedSkill,
        BaseReferences<_$AppDatabase, $PinnedSkillsTable, PinnedSkill>,
      ),
      PinnedSkill,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DiaryEntriesTableTableManager get diaryEntries =>
      $$DiaryEntriesTableTableManager(_db, _db.diaryEntries);
  $$ThoughtRecordsTableTableManager get thoughtRecords =>
      $$ThoughtRecordsTableTableManager(_db, _db.thoughtRecords);
  $$SafetyPlanItemsTableTableManager get safetyPlanItems =>
      $$SafetyPlanItemsTableTableManager(_db, _db.safetyPlanItems);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$SkillSessionLogsTableTableManager get skillSessionLogs =>
      $$SkillSessionLogsTableTableManager(_db, _db.skillSessionLogs);
  $$DiaryCardsTableTableManager get diaryCards =>
      $$DiaryCardsTableTableManager(_db, _db.diaryCards);
  $$CustomSkillsTableTableManager get customSkills =>
      $$CustomSkillsTableTableManager(_db, _db.customSkills);
  $$PinnedSkillsTableTableManager get pinnedSkills =>
      $$PinnedSkillsTableTableManager(_db, _db.pinnedSkills);
}
