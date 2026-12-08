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
  static const VerificationMeta _selectedMeta = const VerificationMeta(
    'selected',
  );
  @override
  late final GeneratedColumn<bool> selected = GeneratedColumn<bool>(
    'selected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("selected" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _readingSourceMeta = const VerificationMeta(
    'readingSource',
  );
  @override
  late final GeneratedColumn<String> readingSource = GeneratedColumn<String>(
    'reading_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('anki'),
  );
  static const VerificationMeta _readingChoicesMeta = const VerificationMeta(
    'readingChoices',
  );
  @override
  late final GeneratedColumn<String> readingChoices = GeneratedColumn<String>(
    'reading_choices',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
    selected,
    readingSource,
    readingChoices,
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
    if (data.containsKey('selected')) {
      context.handle(
        _selectedMeta,
        selected.isAcceptableOrUnknown(data['selected']!, _selectedMeta),
      );
    }
    if (data.containsKey('reading_source')) {
      context.handle(
        _readingSourceMeta,
        readingSource.isAcceptableOrUnknown(
          data['reading_source']!,
          _readingSourceMeta,
        ),
      );
    }
    if (data.containsKey('reading_choices')) {
      context.handle(
        _readingChoicesMeta,
        readingChoices.isAcceptableOrUnknown(
          data['reading_choices']!,
          _readingChoicesMeta,
        ),
      );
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
      selected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}selected'],
      )!,
      readingSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_source'],
      )!,
      readingChoices: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_choices'],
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

  /// R-VAO-8 (schema 4).
  final bool selected;

  /// `ReadingSource.name` (schema 4).
  final String readingSource;

  /// JSON danh sách cách đọc chờ người học chọn (R-VAO-7, schema 4).
  final String readingChoices;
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
    required this.selected,
    required this.readingSource,
    required this.readingChoices,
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
    map['selected'] = Variable<bool>(selected);
    map['reading_source'] = Variable<String>(readingSource);
    map['reading_choices'] = Variable<String>(readingChoices);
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
      selected: Value(selected),
      readingSource: Value(readingSource),
      readingChoices: Value(readingChoices),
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
      selected: serializer.fromJson<bool>(json['selected']),
      readingSource: serializer.fromJson<String>(json['readingSource']),
      readingChoices: serializer.fromJson<String>(json['readingChoices']),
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
      'selected': serializer.toJson<bool>(selected),
      'readingSource': serializer.toJson<String>(readingSource),
      'readingChoices': serializer.toJson<String>(readingChoices),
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
    bool? selected,
    String? readingSource,
    String? readingChoices,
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
    selected: selected ?? this.selected,
    readingSource: readingSource ?? this.readingSource,
    readingChoices: readingChoices ?? this.readingChoices,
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
      selected: data.selected.present ? data.selected.value : this.selected,
      readingSource: data.readingSource.present
          ? data.readingSource.value
          : this.readingSource,
      readingChoices: data.readingChoices.present
          ? data.readingChoices.value
          : this.readingChoices,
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
          ..write('addedOn: $addedOn, ')
          ..write('selected: $selected, ')
          ..write('readingSource: $readingSource, ')
          ..write('readingChoices: $readingChoices')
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
    selected,
    readingSource,
    readingChoices,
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
          other.addedOn == this.addedOn &&
          other.selected == this.selected &&
          other.readingSource == this.readingSource &&
          other.readingChoices == this.readingChoices);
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
  final Value<bool> selected;
  final Value<String> readingSource;
  final Value<String> readingChoices;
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
    this.selected = const Value.absent(),
    this.readingSource = const Value.absent(),
    this.readingChoices = const Value.absent(),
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
    this.selected = const Value.absent(),
    this.readingSource = const Value.absent(),
    this.readingChoices = const Value.absent(),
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
    Expression<bool>? selected,
    Expression<String>? readingSource,
    Expression<String>? readingChoices,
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
      if (selected != null) 'selected': selected,
      if (readingSource != null) 'reading_source': readingSource,
      if (readingChoices != null) 'reading_choices': readingChoices,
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
    Value<bool>? selected,
    Value<String>? readingSource,
    Value<String>? readingChoices,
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
      selected: selected ?? this.selected,
      readingSource: readingSource ?? this.readingSource,
      readingChoices: readingChoices ?? this.readingChoices,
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
    if (selected.present) {
      map['selected'] = Variable<bool>(selected.value);
    }
    if (readingSource.present) {
      map['reading_source'] = Variable<String>(readingSource.value);
    }
    if (readingChoices.present) {
      map['reading_choices'] = Variable<String>(readingChoices.value);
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
          ..write('addedOn: $addedOn, ')
          ..write('selected: $selected, ')
          ..write('readingSource: $readingSource, ')
          ..write('readingChoices: $readingChoices')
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

class $SttLogEntriesTable extends SttLogEntries
    with TableInfo<$SttLogEntriesTable, SttLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SttLogEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchedMeta = const VerificationMeta(
    'matched',
  );
  @override
  late final GeneratedColumn<bool> matched = GeneratedColumn<bool>(
    'matched',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("matched" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, at, target, transcript, matched];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stt_log_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SttLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    } else if (isInserting) {
      context.missing(_transcriptMeta);
    }
    if (data.containsKey('matched')) {
      context.handle(
        _matchedMeta,
        matched.isAcceptableOrUnknown(data['matched']!, _matchedMeta),
      );
    } else if (isInserting) {
      context.missing(_matchedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SttLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SttLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      )!,
      matched: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}matched'],
      )!,
    );
  }

  @override
  $SttLogEntriesTable createAlias(String alias) {
    return $SttLogEntriesTable(attachedDatabase, alias);
  }
}

class SttLogRow extends DataClass implements Insertable<SttLogRow> {
  final int id;
  final DateTime at;
  final String target;
  final String transcript;
  final bool matched;
  const SttLogRow({
    required this.id,
    required this.at,
    required this.target,
    required this.transcript,
    required this.matched,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['target'] = Variable<String>(target);
    map['transcript'] = Variable<String>(transcript);
    map['matched'] = Variable<bool>(matched);
    return map;
  }

  SttLogEntriesCompanion toCompanion(bool nullToAbsent) {
    return SttLogEntriesCompanion(
      id: Value(id),
      at: Value(at),
      target: Value(target),
      transcript: Value(transcript),
      matched: Value(matched),
    );
  }

  factory SttLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SttLogRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      target: serializer.fromJson<String>(json['target']),
      transcript: serializer.fromJson<String>(json['transcript']),
      matched: serializer.fromJson<bool>(json['matched']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'target': serializer.toJson<String>(target),
      'transcript': serializer.toJson<String>(transcript),
      'matched': serializer.toJson<bool>(matched),
    };
  }

  SttLogRow copyWith({
    int? id,
    DateTime? at,
    String? target,
    String? transcript,
    bool? matched,
  }) => SttLogRow(
    id: id ?? this.id,
    at: at ?? this.at,
    target: target ?? this.target,
    transcript: transcript ?? this.transcript,
    matched: matched ?? this.matched,
  );
  SttLogRow copyWithCompanion(SttLogEntriesCompanion data) {
    return SttLogRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      target: data.target.present ? data.target.value : this.target,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      matched: data.matched.present ? data.matched.value : this.matched,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SttLogRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('target: $target, ')
          ..write('transcript: $transcript, ')
          ..write('matched: $matched')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, target, transcript, matched);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SttLogRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.target == this.target &&
          other.transcript == this.transcript &&
          other.matched == this.matched);
}

class SttLogEntriesCompanion extends UpdateCompanion<SttLogRow> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> target;
  final Value<String> transcript;
  final Value<bool> matched;
  const SttLogEntriesCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.target = const Value.absent(),
    this.transcript = const Value.absent(),
    this.matched = const Value.absent(),
  });
  SttLogEntriesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String target,
    required String transcript,
    required bool matched,
  }) : at = Value(at),
       target = Value(target),
       transcript = Value(transcript),
       matched = Value(matched);
  static Insertable<SttLogRow> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? target,
    Expression<String>? transcript,
    Expression<bool>? matched,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (target != null) 'target': target,
      if (transcript != null) 'transcript': transcript,
      if (matched != null) 'matched': matched,
    });
  }

  SttLogEntriesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? target,
    Value<String>? transcript,
    Value<bool>? matched,
  }) {
    return SttLogEntriesCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      target: target ?? this.target,
      transcript: transcript ?? this.transcript,
      matched: matched ?? this.matched,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (matched.present) {
      map['matched'] = Variable<bool>(matched.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SttLogEntriesCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('target: $target, ')
          ..write('transcript: $transcript, ')
          ..write('matched: $matched')
          ..write(')'))
        .toString();
  }
}

class $LapEntriesTable extends LapEntries
    with TableInfo<$LapEntriesTable, LapRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LapEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tookMsMeta = const VerificationMeta('tookMs');
  @override
  late final GeneratedColumn<int> tookMs = GeneratedColumn<int>(
    'took_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstMeta = const VerificationMeta('first');
  @override
  late final GeneratedColumn<bool> first = GeneratedColumn<bool>(
    'first',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("first" IN (0, 1))',
    ),
  );
  static const VerificationMeta _failedMeta = const VerificationMeta('failed');
  @override
  late final GeneratedColumn<bool> failed = GeneratedColumn<bool>(
    'failed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("failed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reviewMeta = const VerificationMeta('review');
  @override
  late final GeneratedColumn<bool> review = GeneratedColumn<bool>(
    'review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("review" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    day,
    cardId,
    tookMs,
    first,
    failed,
    review,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lap_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LapRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('took_ms')) {
      context.handle(
        _tookMsMeta,
        tookMs.isAcceptableOrUnknown(data['took_ms']!, _tookMsMeta),
      );
    } else if (isInserting) {
      context.missing(_tookMsMeta);
    }
    if (data.containsKey('first')) {
      context.handle(
        _firstMeta,
        first.isAcceptableOrUnknown(data['first']!, _firstMeta),
      );
    } else if (isInserting) {
      context.missing(_firstMeta);
    }
    if (data.containsKey('failed')) {
      context.handle(
        _failedMeta,
        failed.isAcceptableOrUnknown(data['failed']!, _failedMeta),
      );
    } else if (isInserting) {
      context.missing(_failedMeta);
    }
    if (data.containsKey('review')) {
      context.handle(
        _reviewMeta,
        review.isAcceptableOrUnknown(data['review']!, _reviewMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LapRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LapRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}day'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      tookMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}took_ms'],
      )!,
      first: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}first'],
      )!,
      failed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}failed'],
      )!,
      review: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}review'],
      )!,
    );
  }

  @override
  $LapEntriesTable createAlias(String alias) {
    return $LapEntriesTable(attachedDatabase, alias);
  }
}

class LapRow extends DataClass implements Insertable<LapRow> {
  final int id;

  /// Ngày học (nửa đêm giờ máy, R-LICH-5).
  final DateTime day;
  final int cardId;
  final int tookMs;

  /// Lần thử đầu của thẻ trong phiên (lần quyết định kết quả, R-TANG-5).
  final bool first;
  final bool failed;

  /// Thẻ ôn (vào app trước hôm nay), không phải từ mới hôm nay.
  final bool review;
  const LapRow({
    required this.id,
    required this.day,
    required this.cardId,
    required this.tookMs,
    required this.first,
    required this.failed,
    required this.review,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day'] = Variable<DateTime>(day);
    map['card_id'] = Variable<int>(cardId);
    map['took_ms'] = Variable<int>(tookMs);
    map['first'] = Variable<bool>(first);
    map['failed'] = Variable<bool>(failed);
    map['review'] = Variable<bool>(review);
    return map;
  }

  LapEntriesCompanion toCompanion(bool nullToAbsent) {
    return LapEntriesCompanion(
      id: Value(id),
      day: Value(day),
      cardId: Value(cardId),
      tookMs: Value(tookMs),
      first: Value(first),
      failed: Value(failed),
      review: Value(review),
    );
  }

  factory LapRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LapRow(
      id: serializer.fromJson<int>(json['id']),
      day: serializer.fromJson<DateTime>(json['day']),
      cardId: serializer.fromJson<int>(json['cardId']),
      tookMs: serializer.fromJson<int>(json['tookMs']),
      first: serializer.fromJson<bool>(json['first']),
      failed: serializer.fromJson<bool>(json['failed']),
      review: serializer.fromJson<bool>(json['review']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'day': serializer.toJson<DateTime>(day),
      'cardId': serializer.toJson<int>(cardId),
      'tookMs': serializer.toJson<int>(tookMs),
      'first': serializer.toJson<bool>(first),
      'failed': serializer.toJson<bool>(failed),
      'review': serializer.toJson<bool>(review),
    };
  }

  LapRow copyWith({
    int? id,
    DateTime? day,
    int? cardId,
    int? tookMs,
    bool? first,
    bool? failed,
    bool? review,
  }) => LapRow(
    id: id ?? this.id,
    day: day ?? this.day,
    cardId: cardId ?? this.cardId,
    tookMs: tookMs ?? this.tookMs,
    first: first ?? this.first,
    failed: failed ?? this.failed,
    review: review ?? this.review,
  );
  LapRow copyWithCompanion(LapEntriesCompanion data) {
    return LapRow(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      tookMs: data.tookMs.present ? data.tookMs.value : this.tookMs,
      first: data.first.present ? data.first.value : this.first,
      failed: data.failed.present ? data.failed.value : this.failed,
      review: data.review.present ? data.review.value : this.review,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LapRow(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('cardId: $cardId, ')
          ..write('tookMs: $tookMs, ')
          ..write('first: $first, ')
          ..write('failed: $failed, ')
          ..write('review: $review')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, day, cardId, tookMs, first, failed, review);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LapRow &&
          other.id == this.id &&
          other.day == this.day &&
          other.cardId == this.cardId &&
          other.tookMs == this.tookMs &&
          other.first == this.first &&
          other.failed == this.failed &&
          other.review == this.review);
}

class LapEntriesCompanion extends UpdateCompanion<LapRow> {
  final Value<int> id;
  final Value<DateTime> day;
  final Value<int> cardId;
  final Value<int> tookMs;
  final Value<bool> first;
  final Value<bool> failed;
  final Value<bool> review;
  const LapEntriesCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.cardId = const Value.absent(),
    this.tookMs = const Value.absent(),
    this.first = const Value.absent(),
    this.failed = const Value.absent(),
    this.review = const Value.absent(),
  });
  LapEntriesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime day,
    required int cardId,
    required int tookMs,
    required bool first,
    required bool failed,
    required bool review,
  }) : day = Value(day),
       cardId = Value(cardId),
       tookMs = Value(tookMs),
       first = Value(first),
       failed = Value(failed),
       review = Value(review);
  static Insertable<LapRow> custom({
    Expression<int>? id,
    Expression<DateTime>? day,
    Expression<int>? cardId,
    Expression<int>? tookMs,
    Expression<bool>? first,
    Expression<bool>? failed,
    Expression<bool>? review,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (cardId != null) 'card_id': cardId,
      if (tookMs != null) 'took_ms': tookMs,
      if (first != null) 'first': first,
      if (failed != null) 'failed': failed,
      if (review != null) 'review': review,
    });
  }

  LapEntriesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? day,
    Value<int>? cardId,
    Value<int>? tookMs,
    Value<bool>? first,
    Value<bool>? failed,
    Value<bool>? review,
  }) {
    return LapEntriesCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      cardId: cardId ?? this.cardId,
      tookMs: tookMs ?? this.tookMs,
      first: first ?? this.first,
      failed: failed ?? this.failed,
      review: review ?? this.review,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (tookMs.present) {
      map['took_ms'] = Variable<int>(tookMs.value);
    }
    if (first.present) {
      map['first'] = Variable<bool>(first.value);
    }
    if (failed.present) {
      map['failed'] = Variable<bool>(failed.value);
    }
    if (review.present) {
      map['review'] = Variable<bool>(review.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LapEntriesCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('cardId: $cardId, ')
          ..write('tookMs: $tookMs, ')
          ..write('first: $first, ')
          ..write('failed: $failed, ')
          ..write('review: $review')
          ..write(')'))
        .toString();
  }
}

class $BudgetEntriesTable extends BudgetEntries
    with TableInfo<$BudgetEntriesTable, BudgetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'budget_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetRow> instance, {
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
  BudgetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetRow(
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
  $BudgetEntriesTable createAlias(String alias) {
    return $BudgetEntriesTable(attachedDatabase, alias);
  }
}

class BudgetRow extends DataClass implements Insertable<BudgetRow> {
  final int id;
  final String json;
  const BudgetRow({required this.id, required this.json});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['json'] = Variable<String>(json);
    return map;
  }

  BudgetEntriesCompanion toCompanion(bool nullToAbsent) {
    return BudgetEntriesCompanion(id: Value(id), json: Value(json));
  }

  factory BudgetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetRow(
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

  BudgetRow copyWith({int? id, String? json}) =>
      BudgetRow(id: id ?? this.id, json: json ?? this.json);
  BudgetRow copyWithCompanion(BudgetEntriesCompanion data) {
    return BudgetRow(
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetRow(')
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
      (other is BudgetRow && other.id == this.id && other.json == this.json);
}

class BudgetEntriesCompanion extends UpdateCompanion<BudgetRow> {
  final Value<int> id;
  final Value<String> json;
  const BudgetEntriesCompanion({
    this.id = const Value.absent(),
    this.json = const Value.absent(),
  });
  BudgetEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String json,
  }) : json = Value(json);
  static Insertable<BudgetRow> custom({
    Expression<int>? id,
    Expression<String>? json,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (json != null) 'json': json,
    });
  }

  BudgetEntriesCompanion copyWith({Value<int>? id, Value<String>? json}) {
    return BudgetEntriesCompanion(id: id ?? this.id, json: json ?? this.json);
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
    return (StringBuffer('BudgetEntriesCompanion(')
          ..write('id: $id, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }
}

class $WaitingEntriesTable extends WaitingEntries
    with TableInfo<$WaitingEntriesTable, WaitingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaitingEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _firstSeenMeta = const VerificationMeta(
    'firstSeen',
  );
  @override
  late final GeneratedColumn<DateTime> firstSeen = GeneratedColumn<DateTime>(
    'first_seen',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalTierMeta = const VerificationMeta(
    'intervalTier',
  );
  @override
  late final GeneratedColumn<int> intervalTier = GeneratedColumn<int>(
    'interval_tier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceOrderMeta = const VerificationMeta(
    'sourceOrder',
  );
  @override
  late final GeneratedColumn<int> sourceOrder = GeneratedColumn<int>(
    'source_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedMeta = const VerificationMeta(
    'selected',
  );
  @override
  late final GeneratedColumn<bool> selected = GeneratedColumn<bool>(
    'selected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("selected" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingsMeta = const VerificationMeta(
    'readings',
  );
  @override
  late final GeneratedColumn<String> readings = GeneratedColumn<String>(
    'readings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _readingChosenMeta = const VerificationMeta(
    'readingChosen',
  );
  @override
  late final GeneratedColumn<bool> readingChosen = GeneratedColumn<bool>(
    'reading_chosen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reading_chosen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    ankiNoteId,
    firstSeen,
    intervalTier,
    sourceOrder,
    selected,
    note,
    readings,
    readingChosen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'waiting_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaitingRow> instance, {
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
    if (data.containsKey('first_seen')) {
      context.handle(
        _firstSeenMeta,
        firstSeen.isAcceptableOrUnknown(data['first_seen']!, _firstSeenMeta),
      );
    } else if (isInserting) {
      context.missing(_firstSeenMeta);
    }
    if (data.containsKey('interval_tier')) {
      context.handle(
        _intervalTierMeta,
        intervalTier.isAcceptableOrUnknown(
          data['interval_tier']!,
          _intervalTierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalTierMeta);
    }
    if (data.containsKey('source_order')) {
      context.handle(
        _sourceOrderMeta,
        sourceOrder.isAcceptableOrUnknown(
          data['source_order']!,
          _sourceOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceOrderMeta);
    }
    if (data.containsKey('selected')) {
      context.handle(
        _selectedMeta,
        selected.isAcceptableOrUnknown(data['selected']!, _selectedMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('readings')) {
      context.handle(
        _readingsMeta,
        readings.isAcceptableOrUnknown(data['readings']!, _readingsMeta),
      );
    }
    if (data.containsKey('reading_chosen')) {
      context.handle(
        _readingChosenMeta,
        readingChosen.isAcceptableOrUnknown(
          data['reading_chosen']!,
          _readingChosenMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ankiNoteId};
  @override
  WaitingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaitingRow(
      ankiNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anki_note_id'],
      )!,
      firstSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_seen'],
      )!,
      intervalTier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_tier'],
      )!,
      sourceOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_order'],
      )!,
      selected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}selected'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      readings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}readings'],
      )!,
      readingChosen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reading_chosen'],
      )!,
    );
  }

  @override
  $WaitingEntriesTable createAlias(String alias) {
    return $WaitingEntriesTable(attachedDatabase, alias);
  }
}

class WaitingRow extends DataClass implements Insertable<WaitingRow> {
  final int ankiNoteId;

  /// Ngày học app thấy thẻ đủ điều kiện lần đầu.
  final DateTime firstSeen;

  /// Nấc khoảng ôn lúc thấy lần đầu (21, 30, 45 … ngày) — cùng ngày, nấc lớn vào trước.
  final int intervalTier;

  /// Thứ tự Anki trả về trong lần thấy đầu.
  final int sourceOrder;
  final bool selected;

  /// Nội dung đã ghép trường (`AnkiNote`) dạng JSON — để hiện danh sách.
  final String note;

  /// Cách đọc app tự lấy khi Anki không có (JSON, cách đang dùng tạm đứng đầu) — R-VAO-7.
  final String readings;

  /// Người học đã chọn cách đọc trong danh sách Từ chờ vào app (R-VAO-7).
  final bool readingChosen;
  const WaitingRow({
    required this.ankiNoteId,
    required this.firstSeen,
    required this.intervalTier,
    required this.sourceOrder,
    required this.selected,
    required this.note,
    required this.readings,
    required this.readingChosen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anki_note_id'] = Variable<int>(ankiNoteId);
    map['first_seen'] = Variable<DateTime>(firstSeen);
    map['interval_tier'] = Variable<int>(intervalTier);
    map['source_order'] = Variable<int>(sourceOrder);
    map['selected'] = Variable<bool>(selected);
    map['note'] = Variable<String>(note);
    map['readings'] = Variable<String>(readings);
    map['reading_chosen'] = Variable<bool>(readingChosen);
    return map;
  }

  WaitingEntriesCompanion toCompanion(bool nullToAbsent) {
    return WaitingEntriesCompanion(
      ankiNoteId: Value(ankiNoteId),
      firstSeen: Value(firstSeen),
      intervalTier: Value(intervalTier),
      sourceOrder: Value(sourceOrder),
      selected: Value(selected),
      note: Value(note),
      readings: Value(readings),
      readingChosen: Value(readingChosen),
    );
  }

  factory WaitingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaitingRow(
      ankiNoteId: serializer.fromJson<int>(json['ankiNoteId']),
      firstSeen: serializer.fromJson<DateTime>(json['firstSeen']),
      intervalTier: serializer.fromJson<int>(json['intervalTier']),
      sourceOrder: serializer.fromJson<int>(json['sourceOrder']),
      selected: serializer.fromJson<bool>(json['selected']),
      note: serializer.fromJson<String>(json['note']),
      readings: serializer.fromJson<String>(json['readings']),
      readingChosen: serializer.fromJson<bool>(json['readingChosen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ankiNoteId': serializer.toJson<int>(ankiNoteId),
      'firstSeen': serializer.toJson<DateTime>(firstSeen),
      'intervalTier': serializer.toJson<int>(intervalTier),
      'sourceOrder': serializer.toJson<int>(sourceOrder),
      'selected': serializer.toJson<bool>(selected),
      'note': serializer.toJson<String>(note),
      'readings': serializer.toJson<String>(readings),
      'readingChosen': serializer.toJson<bool>(readingChosen),
    };
  }

  WaitingRow copyWith({
    int? ankiNoteId,
    DateTime? firstSeen,
    int? intervalTier,
    int? sourceOrder,
    bool? selected,
    String? note,
    String? readings,
    bool? readingChosen,
  }) => WaitingRow(
    ankiNoteId: ankiNoteId ?? this.ankiNoteId,
    firstSeen: firstSeen ?? this.firstSeen,
    intervalTier: intervalTier ?? this.intervalTier,
    sourceOrder: sourceOrder ?? this.sourceOrder,
    selected: selected ?? this.selected,
    note: note ?? this.note,
    readings: readings ?? this.readings,
    readingChosen: readingChosen ?? this.readingChosen,
  );
  WaitingRow copyWithCompanion(WaitingEntriesCompanion data) {
    return WaitingRow(
      ankiNoteId: data.ankiNoteId.present
          ? data.ankiNoteId.value
          : this.ankiNoteId,
      firstSeen: data.firstSeen.present ? data.firstSeen.value : this.firstSeen,
      intervalTier: data.intervalTier.present
          ? data.intervalTier.value
          : this.intervalTier,
      sourceOrder: data.sourceOrder.present
          ? data.sourceOrder.value
          : this.sourceOrder,
      selected: data.selected.present ? data.selected.value : this.selected,
      note: data.note.present ? data.note.value : this.note,
      readings: data.readings.present ? data.readings.value : this.readings,
      readingChosen: data.readingChosen.present
          ? data.readingChosen.value
          : this.readingChosen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaitingRow(')
          ..write('ankiNoteId: $ankiNoteId, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('intervalTier: $intervalTier, ')
          ..write('sourceOrder: $sourceOrder, ')
          ..write('selected: $selected, ')
          ..write('note: $note, ')
          ..write('readings: $readings, ')
          ..write('readingChosen: $readingChosen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ankiNoteId,
    firstSeen,
    intervalTier,
    sourceOrder,
    selected,
    note,
    readings,
    readingChosen,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaitingRow &&
          other.ankiNoteId == this.ankiNoteId &&
          other.firstSeen == this.firstSeen &&
          other.intervalTier == this.intervalTier &&
          other.sourceOrder == this.sourceOrder &&
          other.selected == this.selected &&
          other.note == this.note &&
          other.readings == this.readings &&
          other.readingChosen == this.readingChosen);
}

class WaitingEntriesCompanion extends UpdateCompanion<WaitingRow> {
  final Value<int> ankiNoteId;
  final Value<DateTime> firstSeen;
  final Value<int> intervalTier;
  final Value<int> sourceOrder;
  final Value<bool> selected;
  final Value<String> note;
  final Value<String> readings;
  final Value<bool> readingChosen;
  const WaitingEntriesCompanion({
    this.ankiNoteId = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.intervalTier = const Value.absent(),
    this.sourceOrder = const Value.absent(),
    this.selected = const Value.absent(),
    this.note = const Value.absent(),
    this.readings = const Value.absent(),
    this.readingChosen = const Value.absent(),
  });
  WaitingEntriesCompanion.insert({
    this.ankiNoteId = const Value.absent(),
    required DateTime firstSeen,
    required int intervalTier,
    required int sourceOrder,
    this.selected = const Value.absent(),
    required String note,
    this.readings = const Value.absent(),
    this.readingChosen = const Value.absent(),
  }) : firstSeen = Value(firstSeen),
       intervalTier = Value(intervalTier),
       sourceOrder = Value(sourceOrder),
       note = Value(note);
  static Insertable<WaitingRow> custom({
    Expression<int>? ankiNoteId,
    Expression<DateTime>? firstSeen,
    Expression<int>? intervalTier,
    Expression<int>? sourceOrder,
    Expression<bool>? selected,
    Expression<String>? note,
    Expression<String>? readings,
    Expression<bool>? readingChosen,
  }) {
    return RawValuesInsertable({
      if (ankiNoteId != null) 'anki_note_id': ankiNoteId,
      if (firstSeen != null) 'first_seen': firstSeen,
      if (intervalTier != null) 'interval_tier': intervalTier,
      if (sourceOrder != null) 'source_order': sourceOrder,
      if (selected != null) 'selected': selected,
      if (note != null) 'note': note,
      if (readings != null) 'readings': readings,
      if (readingChosen != null) 'reading_chosen': readingChosen,
    });
  }

  WaitingEntriesCompanion copyWith({
    Value<int>? ankiNoteId,
    Value<DateTime>? firstSeen,
    Value<int>? intervalTier,
    Value<int>? sourceOrder,
    Value<bool>? selected,
    Value<String>? note,
    Value<String>? readings,
    Value<bool>? readingChosen,
  }) {
    return WaitingEntriesCompanion(
      ankiNoteId: ankiNoteId ?? this.ankiNoteId,
      firstSeen: firstSeen ?? this.firstSeen,
      intervalTier: intervalTier ?? this.intervalTier,
      sourceOrder: sourceOrder ?? this.sourceOrder,
      selected: selected ?? this.selected,
      note: note ?? this.note,
      readings: readings ?? this.readings,
      readingChosen: readingChosen ?? this.readingChosen,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ankiNoteId.present) {
      map['anki_note_id'] = Variable<int>(ankiNoteId.value);
    }
    if (firstSeen.present) {
      map['first_seen'] = Variable<DateTime>(firstSeen.value);
    }
    if (intervalTier.present) {
      map['interval_tier'] = Variable<int>(intervalTier.value);
    }
    if (sourceOrder.present) {
      map['source_order'] = Variable<int>(sourceOrder.value);
    }
    if (selected.present) {
      map['selected'] = Variable<bool>(selected.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (readings.present) {
      map['readings'] = Variable<String>(readings.value);
    }
    if (readingChosen.present) {
      map['reading_chosen'] = Variable<bool>(readingChosen.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaitingEntriesCompanion(')
          ..write('ankiNoteId: $ankiNoteId, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('intervalTier: $intervalTier, ')
          ..write('sourceOrder: $sourceOrder, ')
          ..write('selected: $selected, ')
          ..write('note: $note, ')
          ..write('readings: $readings, ')
          ..write('readingChosen: $readingChosen')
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
  late final $SttLogEntriesTable sttLogEntries = $SttLogEntriesTable(this);
  late final $LapEntriesTable lapEntries = $LapEntriesTable(this);
  late final $BudgetEntriesTable budgetEntries = $BudgetEntriesTable(this);
  late final $WaitingEntriesTable waitingEntries = $WaitingEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cardEntries,
    ankiConfigEntries,
    sttLogEntries,
    lapEntries,
    budgetEntries,
    waitingEntries,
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
      Value<bool> selected,
      Value<String> readingSource,
      Value<String> readingChoices,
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
      Value<bool> selected,
      Value<String> readingSource,
      Value<String> readingChoices,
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

  ColumnFilters<bool> get selected => $composableBuilder(
    column: $table.selected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readingSource => $composableBuilder(
    column: $table.readingSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readingChoices => $composableBuilder(
    column: $table.readingChoices,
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

  ColumnOrderings<bool> get selected => $composableBuilder(
    column: $table.selected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readingSource => $composableBuilder(
    column: $table.readingSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readingChoices => $composableBuilder(
    column: $table.readingChoices,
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

  GeneratedColumn<bool> get selected =>
      $composableBuilder(column: $table.selected, builder: (column) => column);

  GeneratedColumn<String> get readingSource => $composableBuilder(
    column: $table.readingSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readingChoices => $composableBuilder(
    column: $table.readingChoices,
    builder: (column) => column,
  );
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
                Value<bool> selected = const Value.absent(),
                Value<String> readingSource = const Value.absent(),
                Value<String> readingChoices = const Value.absent(),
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
                selected: selected,
                readingSource: readingSource,
                readingChoices: readingChoices,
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
                Value<bool> selected = const Value.absent(),
                Value<String> readingSource = const Value.absent(),
                Value<String> readingChoices = const Value.absent(),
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
                selected: selected,
                readingSource: readingSource,
                readingChoices: readingChoices,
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
typedef $$SttLogEntriesTableCreateCompanionBuilder =
    SttLogEntriesCompanion Function({
      Value<int> id,
      required DateTime at,
      required String target,
      required String transcript,
      required bool matched,
    });
typedef $$SttLogEntriesTableUpdateCompanionBuilder =
    SttLogEntriesCompanion Function({
      Value<int> id,
      Value<DateTime> at,
      Value<String> target,
      Value<String> transcript,
      Value<bool> matched,
    });

class $$SttLogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SttLogEntriesTable> {
  $$SttLogEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get matched => $composableBuilder(
    column: $table.matched,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SttLogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SttLogEntriesTable> {
  $$SttLogEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get matched => $composableBuilder(
    column: $table.matched,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SttLogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SttLogEntriesTable> {
  $$SttLogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get matched =>
      $composableBuilder(column: $table.matched, builder: (column) => column);
}

class $$SttLogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SttLogEntriesTable,
          SttLogRow,
          $$SttLogEntriesTableFilterComposer,
          $$SttLogEntriesTableOrderingComposer,
          $$SttLogEntriesTableAnnotationComposer,
          $$SttLogEntriesTableCreateCompanionBuilder,
          $$SttLogEntriesTableUpdateCompanionBuilder,
          (
            SttLogRow,
            BaseReferences<_$AppDatabase, $SttLogEntriesTable, SttLogRow>,
          ),
          SttLogRow,
          PrefetchHooks Function()
        > {
  $$SttLogEntriesTableTableManager(_$AppDatabase db, $SttLogEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SttLogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SttLogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SttLogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<bool> matched = const Value.absent(),
              }) => SttLogEntriesCompanion(
                id: id,
                at: at,
                target: target,
                transcript: transcript,
                matched: matched,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String target,
                required String transcript,
                required bool matched,
              }) => SttLogEntriesCompanion.insert(
                id: id,
                at: at,
                target: target,
                transcript: transcript,
                matched: matched,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SttLogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SttLogEntriesTable,
      SttLogRow,
      $$SttLogEntriesTableFilterComposer,
      $$SttLogEntriesTableOrderingComposer,
      $$SttLogEntriesTableAnnotationComposer,
      $$SttLogEntriesTableCreateCompanionBuilder,
      $$SttLogEntriesTableUpdateCompanionBuilder,
      (
        SttLogRow,
        BaseReferences<_$AppDatabase, $SttLogEntriesTable, SttLogRow>,
      ),
      SttLogRow,
      PrefetchHooks Function()
    >;
typedef $$LapEntriesTableCreateCompanionBuilder =
    LapEntriesCompanion Function({
      Value<int> id,
      required DateTime day,
      required int cardId,
      required int tookMs,
      required bool first,
      required bool failed,
      required bool review,
    });
typedef $$LapEntriesTableUpdateCompanionBuilder =
    LapEntriesCompanion Function({
      Value<int> id,
      Value<DateTime> day,
      Value<int> cardId,
      Value<int> tookMs,
      Value<bool> first,
      Value<bool> failed,
      Value<bool> review,
    });

class $$LapEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LapEntriesTable> {
  $$LapEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tookMs => $composableBuilder(
    column: $table.tookMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get first => $composableBuilder(
    column: $table.first,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LapEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LapEntriesTable> {
  $$LapEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tookMs => $composableBuilder(
    column: $table.tookMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get first => $composableBuilder(
    column: $table.first,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LapEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LapEntriesTable> {
  $$LapEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get tookMs =>
      $composableBuilder(column: $table.tookMs, builder: (column) => column);

  GeneratedColumn<bool> get first =>
      $composableBuilder(column: $table.first, builder: (column) => column);

  GeneratedColumn<bool> get failed =>
      $composableBuilder(column: $table.failed, builder: (column) => column);

  GeneratedColumn<bool> get review =>
      $composableBuilder(column: $table.review, builder: (column) => column);
}

class $$LapEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LapEntriesTable,
          LapRow,
          $$LapEntriesTableFilterComposer,
          $$LapEntriesTableOrderingComposer,
          $$LapEntriesTableAnnotationComposer,
          $$LapEntriesTableCreateCompanionBuilder,
          $$LapEntriesTableUpdateCompanionBuilder,
          (LapRow, BaseReferences<_$AppDatabase, $LapEntriesTable, LapRow>),
          LapRow,
          PrefetchHooks Function()
        > {
  $$LapEntriesTableTableManager(_$AppDatabase db, $LapEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LapEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LapEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LapEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> day = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<int> tookMs = const Value.absent(),
                Value<bool> first = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<bool> review = const Value.absent(),
              }) => LapEntriesCompanion(
                id: id,
                day: day,
                cardId: cardId,
                tookMs: tookMs,
                first: first,
                failed: failed,
                review: review,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime day,
                required int cardId,
                required int tookMs,
                required bool first,
                required bool failed,
                required bool review,
              }) => LapEntriesCompanion.insert(
                id: id,
                day: day,
                cardId: cardId,
                tookMs: tookMs,
                first: first,
                failed: failed,
                review: review,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LapEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LapEntriesTable,
      LapRow,
      $$LapEntriesTableFilterComposer,
      $$LapEntriesTableOrderingComposer,
      $$LapEntriesTableAnnotationComposer,
      $$LapEntriesTableCreateCompanionBuilder,
      $$LapEntriesTableUpdateCompanionBuilder,
      (LapRow, BaseReferences<_$AppDatabase, $LapEntriesTable, LapRow>),
      LapRow,
      PrefetchHooks Function()
    >;
typedef $$BudgetEntriesTableCreateCompanionBuilder =
    BudgetEntriesCompanion Function({Value<int> id, required String json});
typedef $$BudgetEntriesTableUpdateCompanionBuilder =
    BudgetEntriesCompanion Function({Value<int> id, Value<String> json});

class $$BudgetEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetEntriesTable> {
  $$BudgetEntriesTableFilterComposer({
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

class $$BudgetEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetEntriesTable> {
  $$BudgetEntriesTableOrderingComposer({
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

class $$BudgetEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetEntriesTable> {
  $$BudgetEntriesTableAnnotationComposer({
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

class $$BudgetEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetEntriesTable,
          BudgetRow,
          $$BudgetEntriesTableFilterComposer,
          $$BudgetEntriesTableOrderingComposer,
          $$BudgetEntriesTableAnnotationComposer,
          $$BudgetEntriesTableCreateCompanionBuilder,
          $$BudgetEntriesTableUpdateCompanionBuilder,
          (
            BudgetRow,
            BaseReferences<_$AppDatabase, $BudgetEntriesTable, BudgetRow>,
          ),
          BudgetRow,
          PrefetchHooks Function()
        > {
  $$BudgetEntriesTableTableManager(_$AppDatabase db, $BudgetEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> json = const Value.absent(),
              }) => BudgetEntriesCompanion(id: id, json: json),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String json}) =>
                  BudgetEntriesCompanion.insert(id: id, json: json),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetEntriesTable,
      BudgetRow,
      $$BudgetEntriesTableFilterComposer,
      $$BudgetEntriesTableOrderingComposer,
      $$BudgetEntriesTableAnnotationComposer,
      $$BudgetEntriesTableCreateCompanionBuilder,
      $$BudgetEntriesTableUpdateCompanionBuilder,
      (
        BudgetRow,
        BaseReferences<_$AppDatabase, $BudgetEntriesTable, BudgetRow>,
      ),
      BudgetRow,
      PrefetchHooks Function()
    >;
typedef $$WaitingEntriesTableCreateCompanionBuilder =
    WaitingEntriesCompanion Function({
      Value<int> ankiNoteId,
      required DateTime firstSeen,
      required int intervalTier,
      required int sourceOrder,
      Value<bool> selected,
      required String note,
      Value<String> readings,
      Value<bool> readingChosen,
    });
typedef $$WaitingEntriesTableUpdateCompanionBuilder =
    WaitingEntriesCompanion Function({
      Value<int> ankiNoteId,
      Value<DateTime> firstSeen,
      Value<int> intervalTier,
      Value<int> sourceOrder,
      Value<bool> selected,
      Value<String> note,
      Value<String> readings,
      Value<bool> readingChosen,
    });

class $$WaitingEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WaitingEntriesTable> {
  $$WaitingEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalTier => $composableBuilder(
    column: $table.intervalTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceOrder => $composableBuilder(
    column: $table.sourceOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get selected => $composableBuilder(
    column: $table.selected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readings => $composableBuilder(
    column: $table.readings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get readingChosen => $composableBuilder(
    column: $table.readingChosen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaitingEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WaitingEntriesTable> {
  $$WaitingEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalTier => $composableBuilder(
    column: $table.intervalTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceOrder => $composableBuilder(
    column: $table.sourceOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get selected => $composableBuilder(
    column: $table.selected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readings => $composableBuilder(
    column: $table.readings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get readingChosen => $composableBuilder(
    column: $table.readingChosen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaitingEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaitingEntriesTable> {
  $$WaitingEntriesTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get firstSeen =>
      $composableBuilder(column: $table.firstSeen, builder: (column) => column);

  GeneratedColumn<int> get intervalTier => $composableBuilder(
    column: $table.intervalTier,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceOrder => $composableBuilder(
    column: $table.sourceOrder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get selected =>
      $composableBuilder(column: $table.selected, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get readings =>
      $composableBuilder(column: $table.readings, builder: (column) => column);

  GeneratedColumn<bool> get readingChosen => $composableBuilder(
    column: $table.readingChosen,
    builder: (column) => column,
  );
}

class $$WaitingEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaitingEntriesTable,
          WaitingRow,
          $$WaitingEntriesTableFilterComposer,
          $$WaitingEntriesTableOrderingComposer,
          $$WaitingEntriesTableAnnotationComposer,
          $$WaitingEntriesTableCreateCompanionBuilder,
          $$WaitingEntriesTableUpdateCompanionBuilder,
          (
            WaitingRow,
            BaseReferences<_$AppDatabase, $WaitingEntriesTable, WaitingRow>,
          ),
          WaitingRow,
          PrefetchHooks Function()
        > {
  $$WaitingEntriesTableTableManager(
    _$AppDatabase db,
    $WaitingEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaitingEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaitingEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaitingEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ankiNoteId = const Value.absent(),
                Value<DateTime> firstSeen = const Value.absent(),
                Value<int> intervalTier = const Value.absent(),
                Value<int> sourceOrder = const Value.absent(),
                Value<bool> selected = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> readings = const Value.absent(),
                Value<bool> readingChosen = const Value.absent(),
              }) => WaitingEntriesCompanion(
                ankiNoteId: ankiNoteId,
                firstSeen: firstSeen,
                intervalTier: intervalTier,
                sourceOrder: sourceOrder,
                selected: selected,
                note: note,
                readings: readings,
                readingChosen: readingChosen,
              ),
          createCompanionCallback:
              ({
                Value<int> ankiNoteId = const Value.absent(),
                required DateTime firstSeen,
                required int intervalTier,
                required int sourceOrder,
                Value<bool> selected = const Value.absent(),
                required String note,
                Value<String> readings = const Value.absent(),
                Value<bool> readingChosen = const Value.absent(),
              }) => WaitingEntriesCompanion.insert(
                ankiNoteId: ankiNoteId,
                firstSeen: firstSeen,
                intervalTier: intervalTier,
                sourceOrder: sourceOrder,
                selected: selected,
                note: note,
                readings: readings,
                readingChosen: readingChosen,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaitingEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaitingEntriesTable,
      WaitingRow,
      $$WaitingEntriesTableFilterComposer,
      $$WaitingEntriesTableOrderingComposer,
      $$WaitingEntriesTableAnnotationComposer,
      $$WaitingEntriesTableCreateCompanionBuilder,
      $$WaitingEntriesTableUpdateCompanionBuilder,
      (
        WaitingRow,
        BaseReferences<_$AppDatabase, $WaitingEntriesTable, WaitingRow>,
      ),
      WaitingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CardEntriesTableTableManager get cardEntries =>
      $$CardEntriesTableTableManager(_db, _db.cardEntries);
  $$AnkiConfigEntriesTableTableManager get ankiConfigEntries =>
      $$AnkiConfigEntriesTableTableManager(_db, _db.ankiConfigEntries);
  $$SttLogEntriesTableTableManager get sttLogEntries =>
      $$SttLogEntriesTableTableManager(_db, _db.sttLogEntries);
  $$LapEntriesTableTableManager get lapEntries =>
      $$LapEntriesTableTableManager(_db, _db.lapEntries);
  $$BudgetEntriesTableTableManager get budgetEntries =>
      $$BudgetEntriesTableTableManager(_db, _db.budgetEntries);
  $$WaitingEntriesTableTableManager get waitingEntries =>
      $$WaitingEntriesTableTableManager(_db, _db.waitingEntries);
}
