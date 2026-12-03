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
          ..write('intensityAfter: $intensityAfter')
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
          other.intensityAfter == this.intensityAfter);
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
          ..write('intensityAfter: $intensityAfter')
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
  final int sortOrder;
  const SafetyPlanItem({
    required this.id,
    required this.uuid,
    required this.updatedAt,
    required this.category,
    required this.title,
    this.details,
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
    int? sortOrder,
  }) => SafetyPlanItem(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    updatedAt: updatedAt ?? this.updatedAt,
    category: category ?? this.category,
    title: title ?? this.title,
    details: details.present ? details.value : this.details,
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
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, updatedAt, category, title, details, sortOrder);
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
          other.sortOrder == this.sortOrder);
}

class SafetyPlanItemsCompanion extends UpdateCompanion<SafetyPlanItem> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> updatedAt;
  final Value<String> category;
  final Value<String> title;
  final Value<String?> details;
  final Value<int> sortOrder;
  const SafetyPlanItemsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.details = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  SafetyPlanItemsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String category,
    required String title,
    this.details = const Value.absent(),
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
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (details != null) 'details': details,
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
    Value<int>? sortOrder,
  }) {
    return SafetyPlanItemsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      title: title ?? this.title,
      details: details ?? this.details,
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DiaryEntriesTable diaryEntries = $DiaryEntriesTable(this);
  late final $ThoughtRecordsTable thoughtRecords = $ThoughtRecordsTable(this);
  late final $SafetyPlanItemsTable safetyPlanItems = $SafetyPlanItemsTable(
    this,
  );
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    diaryEntries,
    thoughtRecords,
    safetyPlanItems,
    appMeta,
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
                Value<int> sortOrder = const Value.absent(),
              }) => SafetyPlanItemsCompanion(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                category: category,
                title: title,
                details: details,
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
                Value<int> sortOrder = const Value.absent(),
              }) => SafetyPlanItemsCompanion.insert(
                id: id,
                uuid: uuid,
                updatedAt: updatedAt,
                category: category,
                title: title,
                details: details,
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
}
