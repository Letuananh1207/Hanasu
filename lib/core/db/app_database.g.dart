// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CardEntriesTable extends CardEntries
    with TableInfo<$CardEntriesTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ankiNoteIdMeta = const VerificationMeta(
    'ankiNoteId',
  );
  @override
  late final GeneratedColumn<int> ankiNoteId = GeneratedColumn<int>(
    'anki_note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningViMeta = const VerificationMeta(
    'meaningVi',
  );
  @override
  late final GeneratedColumn<String> meaningVi = GeneratedColumn<String>(
    'meaning_vi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _situationsViMeta = const VerificationMeta(
    'situationsVi',
  );
  @override
  late final GeneratedColumn<String> situationsVi = GeneratedColumn<String>(
    'situations_vi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<String> tier = GeneratedColumn<String>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tier3PassDaysMeta = const VerificationMeta(
    'tier3PassDays',
  );
  @override
  late final GeneratedColumn<int> tier3PassDays = GeneratedColumn<int>(
    'tier3_pass_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalStepMeta = const VerificationMeta(
    'intervalStep',
  );
  @override
  late final GeneratedColumn<int> intervalStep = GeneratedColumn<int>(
    'interval_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedOnMeta = const VerificationMeta(
    'addedOn',
  );
  @override
  late final GeneratedColumn<DateTime> addedOn = GeneratedColumn<DateTime>(
    'added_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ankiNoteId,
    target,
    reading,
    meaningVi,
    situationsVi,
    tier,
    tier3PassDays,
    intervalStep,
    dueDate,
    addedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anki_note_id')) {
      context.handle(
        _ankiNoteIdMeta,
        ankiNoteId.isAcceptableOrUnknown(
          data['anki_note_id']!,
          _ankiNoteIdMeta,
        ),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    } else if (isInserting) {
      context.missing(_readingMeta);
    }
    if (data.containsKey('meaning_vi')) {
      context.handle(
        _meaningViMeta,
        meaningVi.isAcceptableOrUnknown(data['meaning_vi']!, _meaningViMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningViMeta);
    }
    if (data.containsKey('situations_vi')) {
      context.handle(
        _situationsViMeta,
        situationsVi.isAcceptableOrUnknown(
          data['situations_vi']!,
          _situationsViMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_situationsViMeta);
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    } else if (isInserting) {
      context.missing(_tierMeta);
    }
    if (data.containsKey('tier3_pass_days')) {
      context.handle(
        _tier3PassDaysMeta,
        tier3PassDays.isAcceptableOrUnknown(
          data['tier3_pass_days']!,
          _tier3PassDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tier3PassDaysMeta);
    }
    if (data.containsKey('interval_step')) {
      context.handle(
        _intervalStepMeta,
        intervalStep.isAcceptableOrUnknown(
          data['interval_step']!,
          _intervalStepMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalStepMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('added_on')) {
      context.handle(
        _addedOnMeta,
        addedOn.isAcceptableOrUnknown(data['added_on']!, _addedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_addedOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ankiNoteId};
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      ankiNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anki_note_id'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      meaningVi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning_vi'],
      )!,
      situationsVi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}situations_vi'],
      )!,
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tier'],
      )!,
      tier3PassDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tier3_pass_days'],
      )!,
      intervalStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_step'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      )!,
      addedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_on'],
      )!,
    );
  }

  @override
  $CardEntriesTable createAlias(String alias) {
    return $CardEntriesTable(attachedDatabase, alias);
  }
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final int ankiNoteId;
  final String target;
  final String reading;
  final String meaningVi;

  /// Danh sách tình huống, lưu dạng JSON.
  final String situationsVi;

  /// Tên `CardTier` (`tier1` · `tier2` · `tier3` · `graduated`).
  final String tier;
  final int tier3PassDays;
  final int intervalStep;

  /// Nửa đêm giờ máy của ngày đến hạn.
  final DateTime dueDate;
  final DateTime addedOn;
  const CardRow({
    required this.ankiNoteId,
    required this.target,
    required this.reading,
    required this.meaningVi,
    required this.situationsVi,
    required this.tier,
    required this.tier3PassDays,
    required this.intervalStep,
    required this.dueDate,
    required this.addedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anki_note_id'] = Variable<int>(ankiNoteId);
    map['target'] = Variable<String>(target);
    map['reading'] = Variable<String>(reading);
    map['meaning_vi'] = Variable<String>(meaningVi);
    map['situations_vi'] = Variable<String>(situationsVi);
    map['tier'] = Variable<String>(tier);
    map['tier3_pass_days'] = Variable<int>(tier3PassDays);
    map['interval_step'] = Variable<int>(intervalStep);
    map['due_date'] = Variable<DateTime>(dueDate);
    map['added_on'] = Variable<DateTime>(addedOn);
    return map;
  }

  CardEntriesCompanion toCompanion(bool nullToAbsent) {
    return CardEntriesCompanion(
      ankiNoteId: Value(ankiNoteId),
      target: Value(target),
      reading: Value(reading),
      meaningVi: Value(meaningVi),
      situationsVi: Value(situationsVi),
      tier: Value(tier),
      tier3PassDays: Value(tier3PassDays),
      intervalStep: Value(intervalStep),
      dueDate: Value(dueDate),
      addedOn: Value(addedOn),
    );
  }

  factory CardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      ankiNoteId: serializer.fromJson<int>(json['ankiNoteId']),
      target: serializer.fromJson<String>(json['target']),
      reading: serializer.fromJson<String>(json['reading']),
      meaningVi: serializer.fromJson<String>(json['meaningVi']),
      situationsVi: serializer.fromJson<String>(json['situationsVi']),
      tier: serializer.fromJson<String>(json['tier']),
      tier3PassDays: serializer.fromJson<int>(json['tier3PassDays']),
      intervalStep: serializer.fromJson<int>(json['intervalStep']),
      dueDate: serializer.fromJson<DateTime>(json['dueDate']),
      addedOn: serializer.fromJson<DateTime>(json['addedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ankiNoteId': serializer.toJson<int>(ankiNoteId),
      'target': serializer.toJson<String>(target),
      'reading': serializer.toJson<String>(reading),
      'meaningVi': serializer.toJson<String>(meaningVi),
      'situationsVi': serializer.toJson<String>(situationsVi),
      'tier': serializer.toJson<String>(tier),
      'tier3PassDays': serializer.toJson<int>(tier3PassDays),
      'intervalStep': serializer.toJson<int>(intervalStep),
      'dueDate': serializer.toJson<DateTime>(dueDate),
      'addedOn': serializer.toJson<DateTime>(addedOn),
    };
  }

  CardRow copyWith({
    int? ankiNoteId,
    String? target,
    String? reading,
    String? meaningVi,
    String? situationsVi,
    String? tier,
    int? tier3PassDays,
    int? intervalStep,
    DateTime? dueDate,
    DateTime? addedOn,
  }) => CardRow(
    ankiNoteId: ankiNoteId ?? this.ankiNoteId,
    target: target ?? this.target,
    reading: reading ?? this.reading,
    meaningVi: meaningVi ?? this.meaningVi,
    situationsVi: situationsVi ?? this.situationsVi,
    tier: tier ?? this.tier,
    tier3PassDays: tier3PassDays ?? this.tier3PassDays,
    intervalStep: intervalStep ?? this.intervalStep,
    dueDate: dueDate ?? this.dueDate,
    addedOn: addedOn ?? this.addedOn,
  );
  CardRow copyWithCompanion(CardEntriesCompanion data) {
    return CardRow(
      ankiNoteId: data.ankiNoteId.present
          ? data.ankiNoteId.value
          : this.ankiNoteId,
      target: data.target.present ? data.target.value : this.target,
      reading: data.reading.present ? data.reading.value : this.reading,
      meaningVi: data.meaningVi.present ? data.meaningVi.value : this.meaningVi,
      situationsVi: data.situationsVi.present
          ? data.situationsVi.value
          : this.situationsVi,
      tier: data.tier.present ? data.tier.value : this.tier,
      tier3PassDays: data.tier3PassDays.present
          ? data.tier3PassDays.value
          : this.tier3PassDays,
      intervalStep: data.intervalStep.present
          ? data.intervalStep.value
          : this.intervalStep,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      addedOn: data.addedOn.present ? data.addedOn.value : this.addedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('ankiNoteId: $ankiNoteId, ')
          ..write('target: $target, ')
          ..write('reading: $reading, ')
          ..write('meaningVi: $meaningVi, ')
          ..write('situationsVi: $situationsVi, ')
          ..write('tier: $tier, ')
          ..write('tier3PassDays: $tier3PassDays, ')
          ..write('intervalStep: $intervalStep, ')
          ..write('dueDate: $dueDate, ')
          ..write('addedOn: $addedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ankiNoteId,
    target,
    reading,
    meaningVi,
    situationsVi,
    tier,
    tier3PassDays,
    intervalStep,
    dueDate,
    addedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.ankiNoteId == this.ankiNoteId &&
          other.target == this.target &&
          other.reading == this.reading &&
          other.meaningVi == this.meaningVi &&
          other.situationsVi == this.situationsVi &&
          other.tier == this.tier &&
          other.tier3PassDays == this.tier3PassDays &&
          other.intervalStep == this.intervalStep &&
          other.dueDate == this.dueDate &&
          other.addedOn == this.addedOn);
}

class CardEntriesCompanion extends UpdateCompanion<CardRow> {
  final Value<int> ankiNoteId;
  final Value<String> target;
  final Value<String> reading;
  final Value<String> meaningVi;
  final Value<String> situationsVi;
  final Value<String> tier;
  final Value<int> tier3PassDays;
  final Value<int> intervalStep;
  final Value<DateTime> dueDate;
  final Value<DateTime> addedOn;
  const CardEntriesCompanion({
    this.ankiNoteId = const Value.absent(),
    this.target = const Value.absent(),
    this.reading = const Value.absent(),
    this.meaningVi = const Value.absent(),
    this.situationsVi = const Value.absent(),
    this.tier = const Value.absent(),
    this.tier3PassDays = const Value.absent(),
    this.intervalStep = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.addedOn = const Value.absent(),
  });
  CardEntriesCompanion.insert({
    this.ankiNoteId = const Value.absent(),
    required String target,
    required String reading,
    required String meaningVi,
    required String situationsVi,
    required String tier,
    required int tier3PassDays,
    required int intervalStep,
    required DateTime dueDate,
    required DateTime addedOn,
  }) : target = Value(target),
       reading = Value(reading),
       meaningVi = Value(meaningVi),
       situationsVi = Value(situationsVi),
       tier = Value(tier),
       tier3PassDays = Value(tier3PassDays),
       intervalStep = Value(intervalStep),
       dueDate = Value(dueDate),
       addedOn = Value(addedOn);
  static Insertable<CardRow> custom({
    Expression<int>? ankiNoteId,
    Expression<String>? target,
    Expression<String>? reading,
    Expression<String>? meaningVi,
    Expression<String>? situationsVi,
    Expression<String>? tier,
    Expression<int>? tier3PassDays,
    Expression<int>? intervalStep,
    Expression<DateTime>? dueDate,
    Expression<DateTime>? addedOn,
  }) {
    return RawValuesInsertable({
      if (ankiNoteId != null) 'anki_note_id': ankiNoteId,
      if (target != null) 'target': target,
      if (reading != null) 'reading': reading,
      if (meaningVi != null) 'meaning_vi': meaningVi,
      if (situationsVi != null) 'situations_vi': situationsVi,
      if (tier != null) 'tier': tier,
      if (tier3PassDays != null) 'tier3_pass_days': tier3PassDays,
      if (intervalStep != null) 'interval_step': intervalStep,
      if (dueDate != null) 'due_date': dueDate,
      if (addedOn != null) 'added_on': addedOn,
    });
  }

  CardEntriesCompanion copyWith({
    Value<int>? ankiNoteId,
    Value<String>? target,
    Value<String>? reading,
    Value<String>? meaningVi,
    Value<String>? situationsVi,
    Value<String>? tier,
    Value<int>? tier3PassDays,
    Value<int>? intervalStep,
    Value<DateTime>? dueDate,
    Value<DateTime>? addedOn,
  }) {
    return CardEntriesCompanion(
      ankiNoteId: ankiNoteId ?? this.ankiNoteId,
      target: target ?? this.target,
      reading: reading ?? this.reading,
      meaningVi: meaningVi ?? this.meaningVi,
      situationsVi: situationsVi ?? this.situationsVi,
      tier: tier ?? this.tier,
      tier3PassDays: tier3PassDays ?? this.tier3PassDays,
      intervalStep: intervalStep ?? this.intervalStep,
      dueDate: dueDate ?? this.dueDate,
      addedOn: addedOn ?? this.addedOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ankiNoteId.present) {
      map['anki_note_id'] = Variable<int>(ankiNoteId.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (meaningVi.present) {
      map['meaning_vi'] = Variable<String>(meaningVi.value);
    }
    if (situationsVi.present) {
      map['situations_vi'] = Variable<String>(situationsVi.value);
    }
    if (tier.present) {
      map['tier'] = Variable<String>(tier.value);
    }
    if (tier3PassDays.present) {
      map['tier3_pass_days'] = Variable<int>(tier3PassDays.value);
    }
    if (intervalStep.present) {
      map['interval_step'] = Variable<int>(intervalStep.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (addedOn.present) {
      map['added_on'] = Variable<DateTime>(addedOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardEntriesCompanion(')
          ..write('ankiNoteId: $ankiNoteId, ')
          ..write('target: $target, ')
          ..write('reading: $reading, ')
          ..write('meaningVi: $meaningVi, ')
          ..write('situationsVi: $situationsVi, ')
          ..write('tier: $tier, ')
          ..write('tier3PassDays: $tier3PassDays, ')
          ..write('intervalStep: $intervalStep, ')
          ..write('dueDate: $dueDate, ')
          ..write('addedOn: $addedOn')
          ..write(')'))
        .toString();
  }
}

class $AnkiConfigEntriesTable extends AnkiConfigEntries
    with TableInfo<$AnkiConfigEntriesTable, AnkiConfigRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnkiConfigEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anki_config_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnkiConfigRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnkiConfigRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnkiConfigRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $AnkiConfigEntriesTable createAlias(String alias) {
    return $AnkiConfigEntriesTable(attachedDatabase, alias);
  }
}

class AnkiConfigRow extends DataClass implements Insertable<AnkiConfigRow> {
  final int id;
  final String json;
  const AnkiConfigRow({required this.id, required this.json});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['json'] = Variable<String>(json);
    return map;
  }

  AnkiConfigEntriesCompanion toCompanion(bool nullToAbsent) {
    return AnkiConfigEntriesCompanion(id: Value(id), json: Value(json));
  }

  factory AnkiConfigRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnkiConfigRow(
      id: serializer.fromJson<int>(json['id']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'json': serializer.toJson<String>(json),
    };
  }

  AnkiConfigRow copyWith({int? id, String? json}) =>
      AnkiConfigRow(id: id ?? this.id, json: json ?? this.json);
  AnkiConfigRow copyWithCompanion(AnkiConfigEntriesCompanion data) {
    return AnkiConfigRow(
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnkiConfigRow(')
          ..write('id: $id, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnkiConfigRow &&
          other.id == this.id &&
          other.json == this.json);
}

class AnkiConfigEntriesCompanion extends UpdateCompanion<AnkiConfigRow> {
  final Value<int> id;
  final Value<String> json;
  const AnkiConfigEntriesCompanion({
    this.id = const Value.absent(),
    this.json = const Value.absent(),
  });
  AnkiConfigEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String json,
  }) : json = Value(json);
  static Insertable<AnkiConfigRow> custom({
    Expression<int>? id,
    Expression<String>? json,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (json != null) 'json': json,
    });
  }

  AnkiConfigEntriesCompanion copyWith({Value<int>? id, Value<String>? json}) {
    return AnkiConfigEntriesCompanion(
      id: id ?? this.id,
      json: json ?? this.json,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnkiConfigEntriesCompanion(')
          ..write('id: $id, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CardEntriesTable cardEntries = $CardEntriesTable(this);
  late final $AnkiConfigEntriesTable ankiConfigEntries =
      $AnkiConfigEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cardEntries,
    ankiConfigEntries,
  ];
}

typedef $$CardEntriesTableCreateCompanionBuilder =
    CardEntriesCompanion Function({
      Value<int> ankiNoteId,
      required String target,
      required String reading,
      required String meaningVi,
      required String situationsVi,
      required String tier,
      required int tier3PassDays,
      required int intervalStep,
      required DateTime dueDate,
      required DateTime addedOn,
    });
typedef $$CardEntriesTableUpdateCompanionBuilder =
    CardEntriesCompanion Function({
      Value<int> ankiNoteId,
      Value<String> target,
      Value<String> reading,
      Value<String> meaningVi,
      Value<String> situationsVi,
      Value<String> tier,
      Value<int> tier3PassDays,
      Value<int> intervalStep,
      Value<DateTime> dueDate,
      Value<DateTime> addedOn,
    });

class $$CardEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CardEntriesTable> {
  $$CardEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ankiNoteId => $composableBuilder(
    column: $table.ankiNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaningVi => $composableBuilder(
    column: $table.meaningVi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get situationsVi => $composableBuilder(
    column: $table.situationsVi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tier3PassDays => $composableBuilder(
    column: $table.tier3PassDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalStep => $composableBuilder(
    column: $table.intervalStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedOn => $composableBuilder(
    column: $table.addedOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CardEntriesTable> {
  $$CardEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ankiNoteId => $composableBuilder(
    column: $table.ankiNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaningVi => $composableBuilder(
    column: $table.meaningVi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get situationsVi => $composableBuilder(
    column: $table.situationsVi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tier3PassDays => $composableBuilder(
    column: $table.tier3PassDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalStep => $composableBuilder(
    column: $table.intervalStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedOn => $composableBuilder(
    column: $table.addedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardEntriesTable> {
  $$CardEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ankiNoteId => $composableBuilder(
    column: $table.ankiNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get meaningVi =>
      $composableBuilder(column: $table.meaningVi, builder: (column) => column);

  GeneratedColumn<String> get situationsVi => $composableBuilder(
    column: $table.situationsVi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<int> get tier3PassDays => $composableBuilder(
    column: $table.tier3PassDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalStep => $composableBuilder(
    column: $table.intervalStep,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<DateTime> get addedOn =>
      $composableBuilder(column: $table.addedOn, builder: (column) => column);
}

class $$CardEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardEntriesTable,
          CardRow,
          $$CardEntriesTableFilterComposer,
          $$CardEntriesTableOrderingComposer,
          $$CardEntriesTableAnnotationComposer,
          $$CardEntriesTableCreateCompanionBuilder,
          $$CardEntriesTableUpdateCompanionBuilder,
          (CardRow, BaseReferences<_$AppDatabase, $CardEntriesTable, CardRow>),
          CardRow,
          PrefetchHooks Function()
        > {
  $$CardEntriesTableTableManager(_$AppDatabase db, $CardEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ankiNoteId = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> meaningVi = const Value.absent(),
                Value<String> situationsVi = const Value.absent(),
                Value<String> tier = const Value.absent(),
                Value<int> tier3PassDays = const Value.absent(),
                Value<int> intervalStep = const Value.absent(),
                Value<DateTime> dueDate = const Value.absent(),
                Value<DateTime> addedOn = const Value.absent(),
              }) => CardEntriesCompanion(
                ankiNoteId: ankiNoteId,
                target: target,
                reading: reading,
                meaningVi: meaningVi,
                situationsVi: situationsVi,
                tier: tier,
                tier3PassDays: tier3PassDays,
                intervalStep: intervalStep,
                dueDate: dueDate,
                addedOn: addedOn,
              ),
          createCompanionCallback:
              ({
                Value<int> ankiNoteId = const Value.absent(),
                required String target,
                required String reading,
                required String meaningVi,
                required String situationsVi,
                required String tier,
                required int tier3PassDays,
                required int intervalStep,
                required DateTime dueDate,
                required DateTime addedOn,
              }) => CardEntriesCompanion.insert(
                ankiNoteId: ankiNoteId,
                target: target,
                reading: reading,
                meaningVi: meaningVi,
                situationsVi: situationsVi,
                tier: tier,
                tier3PassDays: tier3PassDays,
                intervalStep: intervalStep,
                dueDate: dueDate,
                addedOn: addedOn,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardEntriesTable,
      CardRow,
      $$CardEntriesTableFilterComposer,
      $$CardEntriesTableOrderingComposer,
      $$CardEntriesTableAnnotationComposer,
      $$CardEntriesTableCreateCompanionBuilder,
      $$CardEntriesTableUpdateCompanionBuilder,
      (CardRow, BaseReferences<_$AppDatabase, $CardEntriesTable, CardRow>),
      CardRow,
      PrefetchHooks Function()
    >;
typedef $$AnkiConfigEntriesTableCreateCompanionBuilder =
    AnkiConfigEntriesCompanion Function({Value<int> id, required String json});
typedef $$AnkiConfigEntriesTableUpdateCompanionBuilder =
    AnkiConfigEntriesCompanion Function({Value<int> id, Value<String> json});

class $$AnkiConfigEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AnkiConfigEntriesTable> {
  $$AnkiConfigEntriesTableFilterComposer({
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

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnkiConfigEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AnkiConfigEntriesTable> {
  $$AnkiConfigEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnkiConfigEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnkiConfigEntriesTable> {
  $$AnkiConfigEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$AnkiConfigEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnkiConfigEntriesTable,
          AnkiConfigRow,
          $$AnkiConfigEntriesTableFilterComposer,
          $$AnkiConfigEntriesTableOrderingComposer,
          $$AnkiConfigEntriesTableAnnotationComposer,
          $$AnkiConfigEntriesTableCreateCompanionBuilder,
          $$AnkiConfigEntriesTableUpdateCompanionBuilder,
          (
            AnkiConfigRow,
            BaseReferences<
              _$AppDatabase,
              $AnkiConfigEntriesTable,
              AnkiConfigRow
            >,
          ),
          AnkiConfigRow,
          PrefetchHooks Function()
        > {
  $$AnkiConfigEntriesTableTableManager(
    _$AppDatabase db,
    $AnkiConfigEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnkiConfigEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnkiConfigEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnkiConfigEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> json = const Value.absent(),
              }) => AnkiConfigEntriesCompanion(id: id, json: json),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String json}) =>
                  AnkiConfigEntriesCompanion.insert(id: id, json: json),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnkiConfigEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnkiConfigEntriesTable,
      AnkiConfigRow,
      $$AnkiConfigEntriesTableFilterComposer,
      $$AnkiConfigEntriesTableOrderingComposer,
      $$AnkiConfigEntriesTableAnnotationComposer,
      $$AnkiConfigEntriesTableCreateCompanionBuilder,
      $$AnkiConfigEntriesTableUpdateCompanionBuilder,
      (
        AnkiConfigRow,
        BaseReferences<_$AppDatabase, $AnkiConfigEntriesTable, AnkiConfigRow>,
      ),
      AnkiConfigRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CardEntriesTableTableManager get cardEntries =>
      $$CardEntriesTableTableManager(_db, _db.cardEntries);
  $$AnkiConfigEntriesTableTableManager get ankiConfigEntries =>
      $$AnkiConfigEntriesTableTableManager(_db, _db.ankiConfigEntries);
}
