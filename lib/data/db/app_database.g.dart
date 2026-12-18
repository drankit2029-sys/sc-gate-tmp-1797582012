// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CardsTable extends Cards with TableInfo<$CardsTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _syllabusItemIdMeta = const VerificationMeta(
    'syllabusItemId',
  );
  @override
  late final GeneratedColumn<String> syllabusItemId = GeneratedColumn<String>(
    'syllabus_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frontMeta = const VerificationMeta('front');
  @override
  late final GeneratedColumn<String> front = GeneratedColumn<String>(
    'front',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backMeta = const VerificationMeta('back');
  @override
  late final GeneratedColumn<String> back = GeneratedColumn<String>(
    'back',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardTypeMeta = const VerificationMeta(
    'cardType',
  );
  @override
  late final GeneratedColumn<String> cardType = GeneratedColumn<String>(
    'card_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _causeMeta = const VerificationMeta('cause');
  @override
  late final GeneratedColumn<String> cause = GeneratedColumn<String>(
    'cause',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceAttemptIdMeta = const VerificationMeta(
    'sourceAttemptId',
  );
  @override
  late final GeneratedColumn<int> sourceAttemptId = GeneratedColumn<int>(
    'source_attempt_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('newCard'),
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _scheduledDaysMeta = const VerificationMeta(
    'scheduledDays',
  );
  @override
  late final GeneratedColumn<int> scheduledDays = GeneratedColumn<int>(
    'scheduled_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReviewMeta = const VerificationMeta(
    'lastReview',
  );
  @override
  late final GeneratedColumn<DateTime> lastReview = GeneratedColumn<DateTime>(
    'last_review',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _algorithmVersionMeta = const VerificationMeta(
    'algorithmVersion',
  );
  @override
  late final GeneratedColumn<String> algorithmVersion = GeneratedColumn<String>(
    'algorithm_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('FSRS-6'),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    syllabusItemId,
    front,
    back,
    cardType,
    cause,
    sourceAttemptId,
    imagePath,
    tagsJson,
    stability,
    difficulty,
    dueAt,
    phase,
    step,
    scheduledDays,
    reps,
    lapses,
    lastReview,
    algorithmVersion,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('syllabus_item_id')) {
      context.handle(
        _syllabusItemIdMeta,
        syllabusItemId.isAcceptableOrUnknown(
          data['syllabus_item_id']!,
          _syllabusItemIdMeta,
        ),
      );
    }
    if (data.containsKey('front')) {
      context.handle(
        _frontMeta,
        front.isAcceptableOrUnknown(data['front']!, _frontMeta),
      );
    } else if (isInserting) {
      context.missing(_frontMeta);
    }
    if (data.containsKey('back')) {
      context.handle(
        _backMeta,
        back.isAcceptableOrUnknown(data['back']!, _backMeta),
      );
    } else if (isInserting) {
      context.missing(_backMeta);
    }
    if (data.containsKey('card_type')) {
      context.handle(
        _cardTypeMeta,
        cardType.isAcceptableOrUnknown(data['card_type']!, _cardTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_cardTypeMeta);
    }
    if (data.containsKey('cause')) {
      context.handle(
        _causeMeta,
        cause.isAcceptableOrUnknown(data['cause']!, _causeMeta),
      );
    }
    if (data.containsKey('source_attempt_id')) {
      context.handle(
        _sourceAttemptIdMeta,
        sourceAttemptId.isAcceptableOrUnknown(
          data['source_attempt_id']!,
          _sourceAttemptIdMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('scheduled_days')) {
      context.handle(
        _scheduledDaysMeta,
        scheduledDays.isAcceptableOrUnknown(
          data['scheduled_days']!,
          _scheduledDaysMeta,
        ),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('last_review')) {
      context.handle(
        _lastReviewMeta,
        lastReview.isAcceptableOrUnknown(data['last_review']!, _lastReviewMeta),
      );
    }
    if (data.containsKey('algorithm_version')) {
      context.handle(
        _algorithmVersionMeta,
        algorithmVersion.isAcceptableOrUnknown(
          data['algorithm_version']!,
          _algorithmVersionMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      syllabusItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syllabus_item_id'],
      ),
      front: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front'],
      )!,
      back: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back'],
      )!,
      cardType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_type'],
      )!,
      cause: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cause'],
      ),
      sourceAttemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_attempt_id'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      scheduledDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_days'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      lastReview: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_review'],
      ),
      algorithmVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}algorithm_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final int id;
  final String? syllabusItemId;
  final String front;
  final String back;
  final String cardType;
  final String? cause;
  final int? sourceAttemptId;
  final String? imagePath;
  final String tagsJson;
  final double? stability;
  final double? difficulty;
  final DateTime? dueAt;
  final String phase;
  final int step;
  final int scheduledDays;
  final int reps;
  final int lapses;
  final DateTime? lastReview;
  final String algorithmVersion;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CardRow({
    required this.id,
    this.syllabusItemId,
    required this.front,
    required this.back,
    required this.cardType,
    this.cause,
    this.sourceAttemptId,
    this.imagePath,
    required this.tagsJson,
    this.stability,
    this.difficulty,
    this.dueAt,
    required this.phase,
    required this.step,
    required this.scheduledDays,
    required this.reps,
    required this.lapses,
    this.lastReview,
    required this.algorithmVersion,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || syllabusItemId != null) {
      map['syllabus_item_id'] = Variable<String>(syllabusItemId);
    }
    map['front'] = Variable<String>(front);
    map['back'] = Variable<String>(back);
    map['card_type'] = Variable<String>(cardType);
    if (!nullToAbsent || cause != null) {
      map['cause'] = Variable<String>(cause);
    }
    if (!nullToAbsent || sourceAttemptId != null) {
      map['source_attempt_id'] = Variable<int>(sourceAttemptId);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<DateTime>(dueAt);
    }
    map['phase'] = Variable<String>(phase);
    map['step'] = Variable<int>(step);
    map['scheduled_days'] = Variable<int>(scheduledDays);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    if (!nullToAbsent || lastReview != null) {
      map['last_review'] = Variable<DateTime>(lastReview);
    }
    map['algorithm_version'] = Variable<String>(algorithmVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      syllabusItemId: syllabusItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(syllabusItemId),
      front: Value(front),
      back: Value(back),
      cardType: Value(cardType),
      cause: cause == null && nullToAbsent
          ? const Value.absent()
          : Value(cause),
      sourceAttemptId: sourceAttemptId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceAttemptId),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      tagsJson: Value(tagsJson),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      phase: Value(phase),
      step: Value(step),
      scheduledDays: Value(scheduledDays),
      reps: Value(reps),
      lapses: Value(lapses),
      lastReview: lastReview == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReview),
      algorithmVersion: Value(algorithmVersion),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      id: serializer.fromJson<int>(json['id']),
      syllabusItemId: serializer.fromJson<String?>(json['syllabusItemId']),
      front: serializer.fromJson<String>(json['front']),
      back: serializer.fromJson<String>(json['back']),
      cardType: serializer.fromJson<String>(json['cardType']),
      cause: serializer.fromJson<String?>(json['cause']),
      sourceAttemptId: serializer.fromJson<int?>(json['sourceAttemptId']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      phase: serializer.fromJson<String>(json['phase']),
      step: serializer.fromJson<int>(json['step']),
      scheduledDays: serializer.fromJson<int>(json['scheduledDays']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      lastReview: serializer.fromJson<DateTime?>(json['lastReview']),
      algorithmVersion: serializer.fromJson<String>(json['algorithmVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syllabusItemId': serializer.toJson<String?>(syllabusItemId),
      'front': serializer.toJson<String>(front),
      'back': serializer.toJson<String>(back),
      'cardType': serializer.toJson<String>(cardType),
      'cause': serializer.toJson<String?>(cause),
      'sourceAttemptId': serializer.toJson<int?>(sourceAttemptId),
      'imagePath': serializer.toJson<String?>(imagePath),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'phase': serializer.toJson<String>(phase),
      'step': serializer.toJson<int>(step),
      'scheduledDays': serializer.toJson<int>(scheduledDays),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'lastReview': serializer.toJson<DateTime?>(lastReview),
      'algorithmVersion': serializer.toJson<String>(algorithmVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CardRow copyWith({
    int? id,
    Value<String?> syllabusItemId = const Value.absent(),
    String? front,
    String? back,
    String? cardType,
    Value<String?> cause = const Value.absent(),
    Value<int?> sourceAttemptId = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    String? tagsJson,
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    Value<DateTime?> dueAt = const Value.absent(),
    String? phase,
    int? step,
    int? scheduledDays,
    int? reps,
    int? lapses,
    Value<DateTime?> lastReview = const Value.absent(),
    String? algorithmVersion,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CardRow(
    id: id ?? this.id,
    syllabusItemId: syllabusItemId.present
        ? syllabusItemId.value
        : this.syllabusItemId,
    front: front ?? this.front,
    back: back ?? this.back,
    cardType: cardType ?? this.cardType,
    cause: cause.present ? cause.value : this.cause,
    sourceAttemptId: sourceAttemptId.present
        ? sourceAttemptId.value
        : this.sourceAttemptId,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    tagsJson: tagsJson ?? this.tagsJson,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    phase: phase ?? this.phase,
    step: step ?? this.step,
    scheduledDays: scheduledDays ?? this.scheduledDays,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    lastReview: lastReview.present ? lastReview.value : this.lastReview,
    algorithmVersion: algorithmVersion ?? this.algorithmVersion,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CardRow copyWithCompanion(CardsCompanion data) {
    return CardRow(
      id: data.id.present ? data.id.value : this.id,
      syllabusItemId: data.syllabusItemId.present
          ? data.syllabusItemId.value
          : this.syllabusItemId,
      front: data.front.present ? data.front.value : this.front,
      back: data.back.present ? data.back.value : this.back,
      cardType: data.cardType.present ? data.cardType.value : this.cardType,
      cause: data.cause.present ? data.cause.value : this.cause,
      sourceAttemptId: data.sourceAttemptId.present
          ? data.sourceAttemptId.value
          : this.sourceAttemptId,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      phase: data.phase.present ? data.phase.value : this.phase,
      step: data.step.present ? data.step.value : this.step,
      scheduledDays: data.scheduledDays.present
          ? data.scheduledDays.value
          : this.scheduledDays,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      lastReview: data.lastReview.present
          ? data.lastReview.value
          : this.lastReview,
      algorithmVersion: data.algorithmVersion.present
          ? data.algorithmVersion.value
          : this.algorithmVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('id: $id, ')
          ..write('syllabusItemId: $syllabusItemId, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('cardType: $cardType, ')
          ..write('cause: $cause, ')
          ..write('sourceAttemptId: $sourceAttemptId, ')
          ..write('imagePath: $imagePath, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueAt: $dueAt, ')
          ..write('phase: $phase, ')
          ..write('step: $step, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastReview: $lastReview, ')
          ..write('algorithmVersion: $algorithmVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    syllabusItemId,
    front,
    back,
    cardType,
    cause,
    sourceAttemptId,
    imagePath,
    tagsJson,
    stability,
    difficulty,
    dueAt,
    phase,
    step,
    scheduledDays,
    reps,
    lapses,
    lastReview,
    algorithmVersion,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.id == this.id &&
          other.syllabusItemId == this.syllabusItemId &&
          other.front == this.front &&
          other.back == this.back &&
          other.cardType == this.cardType &&
          other.cause == this.cause &&
          other.sourceAttemptId == this.sourceAttemptId &&
          other.imagePath == this.imagePath &&
          other.tagsJson == this.tagsJson &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.dueAt == this.dueAt &&
          other.phase == this.phase &&
          other.step == this.step &&
          other.scheduledDays == this.scheduledDays &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.lastReview == this.lastReview &&
          other.algorithmVersion == this.algorithmVersion &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CardsCompanion extends UpdateCompanion<CardRow> {
  final Value<int> id;
  final Value<String?> syllabusItemId;
  final Value<String> front;
  final Value<String> back;
  final Value<String> cardType;
  final Value<String?> cause;
  final Value<int?> sourceAttemptId;
  final Value<String?> imagePath;
  final Value<String> tagsJson;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<DateTime?> dueAt;
  final Value<String> phase;
  final Value<int> step;
  final Value<int> scheduledDays;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<DateTime?> lastReview;
  final Value<String> algorithmVersion;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.syllabusItemId = const Value.absent(),
    this.front = const Value.absent(),
    this.back = const Value.absent(),
    this.cardType = const Value.absent(),
    this.cause = const Value.absent(),
    this.sourceAttemptId = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.phase = const Value.absent(),
    this.step = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReview = const Value.absent(),
    this.algorithmVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CardsCompanion.insert({
    this.id = const Value.absent(),
    this.syllabusItemId = const Value.absent(),
    required String front,
    required String back,
    required String cardType,
    this.cause = const Value.absent(),
    this.sourceAttemptId = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.phase = const Value.absent(),
    this.step = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.lastReview = const Value.absent(),
    this.algorithmVersion = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : front = Value(front),
       back = Value(back),
       cardType = Value(cardType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CardRow> custom({
    Expression<int>? id,
    Expression<String>? syllabusItemId,
    Expression<String>? front,
    Expression<String>? back,
    Expression<String>? cardType,
    Expression<String>? cause,
    Expression<int>? sourceAttemptId,
    Expression<String>? imagePath,
    Expression<String>? tagsJson,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<DateTime>? dueAt,
    Expression<String>? phase,
    Expression<int>? step,
    Expression<int>? scheduledDays,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<DateTime>? lastReview,
    Expression<String>? algorithmVersion,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syllabusItemId != null) 'syllabus_item_id': syllabusItemId,
      if (front != null) 'front': front,
      if (back != null) 'back': back,
      if (cardType != null) 'card_type': cardType,
      if (cause != null) 'cause': cause,
      if (sourceAttemptId != null) 'source_attempt_id': sourceAttemptId,
      if (imagePath != null) 'image_path': imagePath,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (dueAt != null) 'due_at': dueAt,
      if (phase != null) 'phase': phase,
      if (step != null) 'step': step,
      if (scheduledDays != null) 'scheduled_days': scheduledDays,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (lastReview != null) 'last_review': lastReview,
      if (algorithmVersion != null) 'algorithm_version': algorithmVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CardsCompanion copyWith({
    Value<int>? id,
    Value<String?>? syllabusItemId,
    Value<String>? front,
    Value<String>? back,
    Value<String>? cardType,
    Value<String?>? cause,
    Value<int?>? sourceAttemptId,
    Value<String?>? imagePath,
    Value<String>? tagsJson,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<DateTime?>? dueAt,
    Value<String>? phase,
    Value<int>? step,
    Value<int>? scheduledDays,
    Value<int>? reps,
    Value<int>? lapses,
    Value<DateTime?>? lastReview,
    Value<String>? algorithmVersion,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      syllabusItemId: syllabusItemId ?? this.syllabusItemId,
      front: front ?? this.front,
      back: back ?? this.back,
      cardType: cardType ?? this.cardType,
      cause: cause ?? this.cause,
      sourceAttemptId: sourceAttemptId ?? this.sourceAttemptId,
      imagePath: imagePath ?? this.imagePath,
      tagsJson: tagsJson ?? this.tagsJson,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      dueAt: dueAt ?? this.dueAt,
      phase: phase ?? this.phase,
      step: step ?? this.step,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      lastReview: lastReview ?? this.lastReview,
      algorithmVersion: algorithmVersion ?? this.algorithmVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syllabusItemId.present) {
      map['syllabus_item_id'] = Variable<String>(syllabusItemId.value);
    }
    if (front.present) {
      map['front'] = Variable<String>(front.value);
    }
    if (back.present) {
      map['back'] = Variable<String>(back.value);
    }
    if (cardType.present) {
      map['card_type'] = Variable<String>(cardType.value);
    }
    if (cause.present) {
      map['cause'] = Variable<String>(cause.value);
    }
    if (sourceAttemptId.present) {
      map['source_attempt_id'] = Variable<int>(sourceAttemptId.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (scheduledDays.present) {
      map['scheduled_days'] = Variable<int>(scheduledDays.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (lastReview.present) {
      map['last_review'] = Variable<DateTime>(lastReview.value);
    }
    if (algorithmVersion.present) {
      map['algorithm_version'] = Variable<String>(algorithmVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('syllabusItemId: $syllabusItemId, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('cardType: $cardType, ')
          ..write('cause: $cause, ')
          ..write('sourceAttemptId: $sourceAttemptId, ')
          ..write('imagePath: $imagePath, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueAt: $dueAt, ')
          ..write('phase: $phase, ')
          ..write('step: $step, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('lastReview: $lastReview, ')
          ..write('algorithmVersion: $algorithmVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReviewsTable extends Reviews with TableInfo<$ReviewsTable, ReviewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedDaysMeta = const VerificationMeta(
    'elapsedDays',
  );
  @override
  late final GeneratedColumn<int> elapsedDays = GeneratedColumn<int>(
    'elapsed_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledDaysBeforeMeta =
      const VerificationMeta('scheduledDaysBefore');
  @override
  late final GeneratedColumn<int> scheduledDaysBefore = GeneratedColumn<int>(
    'scheduled_days_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityAfterMeta = const VerificationMeta(
    'stabilityAfter',
  );
  @override
  late final GeneratedColumn<double> stabilityAfter = GeneratedColumn<double>(
    'stability_after',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyAfterMeta = const VerificationMeta(
    'difficultyAfter',
  );
  @override
  late final GeneratedColumn<double> difficultyAfter = GeneratedColumn<double>(
    'difficulty_after',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateAfterMeta = const VerificationMeta(
    'stateAfter',
  );
  @override
  late final GeneratedColumn<String> stateAfter = GeneratedColumn<String>(
    'state_after',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    reviewedAt,
    rating,
    elapsedDays,
    scheduledDaysBefore,
    stabilityAfter,
    difficultyAfter,
    stateAfter,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('elapsed_days')) {
      context.handle(
        _elapsedDaysMeta,
        elapsedDays.isAcceptableOrUnknown(
          data['elapsed_days']!,
          _elapsedDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elapsedDaysMeta);
    }
    if (data.containsKey('scheduled_days_before')) {
      context.handle(
        _scheduledDaysBeforeMeta,
        scheduledDaysBefore.isAcceptableOrUnknown(
          data['scheduled_days_before']!,
          _scheduledDaysBeforeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDaysBeforeMeta);
    }
    if (data.containsKey('stability_after')) {
      context.handle(
        _stabilityAfterMeta,
        stabilityAfter.isAcceptableOrUnknown(
          data['stability_after']!,
          _stabilityAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stabilityAfterMeta);
    }
    if (data.containsKey('difficulty_after')) {
      context.handle(
        _difficultyAfterMeta,
        difficultyAfter.isAcceptableOrUnknown(
          data['difficulty_after']!,
          _difficultyAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_difficultyAfterMeta);
    }
    if (data.containsKey('state_after')) {
      context.handle(
        _stateAfterMeta,
        stateAfter.isAcceptableOrUnknown(data['state_after']!, _stateAfterMeta),
      );
    } else if (isInserting) {
      context.missing(_stateAfterMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      elapsedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_days'],
      )!,
      scheduledDaysBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_days_before'],
      )!,
      stabilityAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability_after'],
      )!,
      difficultyAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty_after'],
      )!,
      stateAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_after'],
      )!,
    );
  }

  @override
  $ReviewsTable createAlias(String alias) {
    return $ReviewsTable(attachedDatabase, alias);
  }
}

class ReviewRow extends DataClass implements Insertable<ReviewRow> {
  final int id;
  final int cardId;
  final DateTime reviewedAt;
  final int rating;
  final int elapsedDays;
  final int scheduledDaysBefore;
  final double stabilityAfter;
  final double difficultyAfter;
  final String stateAfter;
  const ReviewRow({
    required this.id,
    required this.cardId,
    required this.reviewedAt,
    required this.rating,
    required this.elapsedDays,
    required this.scheduledDaysBefore,
    required this.stabilityAfter,
    required this.difficultyAfter,
    required this.stateAfter,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    map['rating'] = Variable<int>(rating);
    map['elapsed_days'] = Variable<int>(elapsedDays);
    map['scheduled_days_before'] = Variable<int>(scheduledDaysBefore);
    map['stability_after'] = Variable<double>(stabilityAfter);
    map['difficulty_after'] = Variable<double>(difficultyAfter);
    map['state_after'] = Variable<String>(stateAfter);
    return map;
  }

  ReviewsCompanion toCompanion(bool nullToAbsent) {
    return ReviewsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      reviewedAt: Value(reviewedAt),
      rating: Value(rating),
      elapsedDays: Value(elapsedDays),
      scheduledDaysBefore: Value(scheduledDaysBefore),
      stabilityAfter: Value(stabilityAfter),
      difficultyAfter: Value(difficultyAfter),
      stateAfter: Value(stateAfter),
    );
  }

  factory ReviewRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewRow(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      rating: serializer.fromJson<int>(json['rating']),
      elapsedDays: serializer.fromJson<int>(json['elapsedDays']),
      scheduledDaysBefore: serializer.fromJson<int>(
        json['scheduledDaysBefore'],
      ),
      stabilityAfter: serializer.fromJson<double>(json['stabilityAfter']),
      difficultyAfter: serializer.fromJson<double>(json['difficultyAfter']),
      stateAfter: serializer.fromJson<String>(json['stateAfter']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'rating': serializer.toJson<int>(rating),
      'elapsedDays': serializer.toJson<int>(elapsedDays),
      'scheduledDaysBefore': serializer.toJson<int>(scheduledDaysBefore),
      'stabilityAfter': serializer.toJson<double>(stabilityAfter),
      'difficultyAfter': serializer.toJson<double>(difficultyAfter),
      'stateAfter': serializer.toJson<String>(stateAfter),
    };
  }

  ReviewRow copyWith({
    int? id,
    int? cardId,
    DateTime? reviewedAt,
    int? rating,
    int? elapsedDays,
    int? scheduledDaysBefore,
    double? stabilityAfter,
    double? difficultyAfter,
    String? stateAfter,
  }) => ReviewRow(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    rating: rating ?? this.rating,
    elapsedDays: elapsedDays ?? this.elapsedDays,
    scheduledDaysBefore: scheduledDaysBefore ?? this.scheduledDaysBefore,
    stabilityAfter: stabilityAfter ?? this.stabilityAfter,
    difficultyAfter: difficultyAfter ?? this.difficultyAfter,
    stateAfter: stateAfter ?? this.stateAfter,
  );
  ReviewRow copyWithCompanion(ReviewsCompanion data) {
    return ReviewRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      rating: data.rating.present ? data.rating.value : this.rating,
      elapsedDays: data.elapsedDays.present
          ? data.elapsedDays.value
          : this.elapsedDays,
      scheduledDaysBefore: data.scheduledDaysBefore.present
          ? data.scheduledDaysBefore.value
          : this.scheduledDaysBefore,
      stabilityAfter: data.stabilityAfter.present
          ? data.stabilityAfter.value
          : this.stabilityAfter,
      difficultyAfter: data.difficultyAfter.present
          ? data.difficultyAfter.value
          : this.difficultyAfter,
      stateAfter: data.stateAfter.present
          ? data.stateAfter.value
          : this.stateAfter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rating: $rating, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('scheduledDaysBefore: $scheduledDaysBefore, ')
          ..write('stabilityAfter: $stabilityAfter, ')
          ..write('difficultyAfter: $difficultyAfter, ')
          ..write('stateAfter: $stateAfter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    reviewedAt,
    rating,
    elapsedDays,
    scheduledDaysBefore,
    stabilityAfter,
    difficultyAfter,
    stateAfter,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.reviewedAt == this.reviewedAt &&
          other.rating == this.rating &&
          other.elapsedDays == this.elapsedDays &&
          other.scheduledDaysBefore == this.scheduledDaysBefore &&
          other.stabilityAfter == this.stabilityAfter &&
          other.difficultyAfter == this.difficultyAfter &&
          other.stateAfter == this.stateAfter);
}

class ReviewsCompanion extends UpdateCompanion<ReviewRow> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<DateTime> reviewedAt;
  final Value<int> rating;
  final Value<int> elapsedDays;
  final Value<int> scheduledDaysBefore;
  final Value<double> stabilityAfter;
  final Value<double> difficultyAfter;
  final Value<String> stateAfter;
  const ReviewsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.elapsedDays = const Value.absent(),
    this.scheduledDaysBefore = const Value.absent(),
    this.stabilityAfter = const Value.absent(),
    this.difficultyAfter = const Value.absent(),
    this.stateAfter = const Value.absent(),
  });
  ReviewsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    required DateTime reviewedAt,
    required int rating,
    required int elapsedDays,
    required int scheduledDaysBefore,
    required double stabilityAfter,
    required double difficultyAfter,
    required String stateAfter,
  }) : cardId = Value(cardId),
       reviewedAt = Value(reviewedAt),
       rating = Value(rating),
       elapsedDays = Value(elapsedDays),
       scheduledDaysBefore = Value(scheduledDaysBefore),
       stabilityAfter = Value(stabilityAfter),
       difficultyAfter = Value(difficultyAfter),
       stateAfter = Value(stateAfter);
  static Insertable<ReviewRow> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<DateTime>? reviewedAt,
    Expression<int>? rating,
    Expression<int>? elapsedDays,
    Expression<int>? scheduledDaysBefore,
    Expression<double>? stabilityAfter,
    Expression<double>? difficultyAfter,
    Expression<String>? stateAfter,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (rating != null) 'rating': rating,
      if (elapsedDays != null) 'elapsed_days': elapsedDays,
      if (scheduledDaysBefore != null)
        'scheduled_days_before': scheduledDaysBefore,
      if (stabilityAfter != null) 'stability_after': stabilityAfter,
      if (difficultyAfter != null) 'difficulty_after': difficultyAfter,
      if (stateAfter != null) 'state_after': stateAfter,
    });
  }

  ReviewsCompanion copyWith({
    Value<int>? id,
    Value<int>? cardId,
    Value<DateTime>? reviewedAt,
    Value<int>? rating,
    Value<int>? elapsedDays,
    Value<int>? scheduledDaysBefore,
    Value<double>? stabilityAfter,
    Value<double>? difficultyAfter,
    Value<String>? stateAfter,
  }) {
    return ReviewsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rating: rating ?? this.rating,
      elapsedDays: elapsedDays ?? this.elapsedDays,
      scheduledDaysBefore: scheduledDaysBefore ?? this.scheduledDaysBefore,
      stabilityAfter: stabilityAfter ?? this.stabilityAfter,
      difficultyAfter: difficultyAfter ?? this.difficultyAfter,
      stateAfter: stateAfter ?? this.stateAfter,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (elapsedDays.present) {
      map['elapsed_days'] = Variable<int>(elapsedDays.value);
    }
    if (scheduledDaysBefore.present) {
      map['scheduled_days_before'] = Variable<int>(scheduledDaysBefore.value);
    }
    if (stabilityAfter.present) {
      map['stability_after'] = Variable<double>(stabilityAfter.value);
    }
    if (difficultyAfter.present) {
      map['difficulty_after'] = Variable<double>(difficultyAfter.value);
    }
    if (stateAfter.present) {
      map['state_after'] = Variable<String>(stateAfter.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rating: $rating, ')
          ..write('elapsedDays: $elapsedDays, ')
          ..write('scheduledDaysBefore: $scheduledDaysBefore, ')
          ..write('stabilityAfter: $stabilityAfter, ')
          ..write('difficultyAfter: $difficultyAfter, ')
          ..write('stateAfter: $stateAfter')
          ..write(')'))
        .toString();
  }
}

class $ProgressTable extends Progress
    with TableInfo<$ProgressTable, ProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syllabusItemIdMeta = const VerificationMeta(
    'syllabusItemId',
  );
  @override
  late final GeneratedColumn<String> syllabusItemId = GeneratedColumn<String>(
    'syllabus_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageIndexMeta = const VerificationMeta(
    'stageIndex',
  );
  @override
  late final GeneratedColumn<int> stageIndex = GeneratedColumn<int>(
    'stage_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [syllabusItemId, stageIndex, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('syllabus_item_id')) {
      context.handle(
        _syllabusItemIdMeta,
        syllabusItemId.isAcceptableOrUnknown(
          data['syllabus_item_id']!,
          _syllabusItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_syllabusItemIdMeta);
    }
    if (data.containsKey('stage_index')) {
      context.handle(
        _stageIndexMeta,
        stageIndex.isAcceptableOrUnknown(data['stage_index']!, _stageIndexMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syllabusItemId};
  @override
  ProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressRow(
      syllabusItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syllabus_item_id'],
      )!,
      stageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stage_index'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProgressTable createAlias(String alias) {
    return $ProgressTable(attachedDatabase, alias);
  }
}

class ProgressRow extends DataClass implements Insertable<ProgressRow> {
  final String syllabusItemId;
  final int stageIndex;
  final DateTime updatedAt;
  const ProgressRow({
    required this.syllabusItemId,
    required this.stageIndex,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['syllabus_item_id'] = Variable<String>(syllabusItemId);
    map['stage_index'] = Variable<int>(stageIndex);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProgressCompanion toCompanion(bool nullToAbsent) {
    return ProgressCompanion(
      syllabusItemId: Value(syllabusItemId),
      stageIndex: Value(stageIndex),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressRow(
      syllabusItemId: serializer.fromJson<String>(json['syllabusItemId']),
      stageIndex: serializer.fromJson<int>(json['stageIndex']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syllabusItemId': serializer.toJson<String>(syllabusItemId),
      'stageIndex': serializer.toJson<int>(stageIndex),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProgressRow copyWith({
    String? syllabusItemId,
    int? stageIndex,
    DateTime? updatedAt,
  }) => ProgressRow(
    syllabusItemId: syllabusItemId ?? this.syllabusItemId,
    stageIndex: stageIndex ?? this.stageIndex,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProgressRow copyWithCompanion(ProgressCompanion data) {
    return ProgressRow(
      syllabusItemId: data.syllabusItemId.present
          ? data.syllabusItemId.value
          : this.syllabusItemId,
      stageIndex: data.stageIndex.present
          ? data.stageIndex.value
          : this.stageIndex,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressRow(')
          ..write('syllabusItemId: $syllabusItemId, ')
          ..write('stageIndex: $stageIndex, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(syllabusItemId, stageIndex, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressRow &&
          other.syllabusItemId == this.syllabusItemId &&
          other.stageIndex == this.stageIndex &&
          other.updatedAt == this.updatedAt);
}

class ProgressCompanion extends UpdateCompanion<ProgressRow> {
  final Value<String> syllabusItemId;
  final Value<int> stageIndex;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProgressCompanion({
    this.syllabusItemId = const Value.absent(),
    this.stageIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressCompanion.insert({
    required String syllabusItemId,
    this.stageIndex = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : syllabusItemId = Value(syllabusItemId),
       updatedAt = Value(updatedAt);
  static Insertable<ProgressRow> custom({
    Expression<String>? syllabusItemId,
    Expression<int>? stageIndex,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syllabusItemId != null) 'syllabus_item_id': syllabusItemId,
      if (stageIndex != null) 'stage_index': stageIndex,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressCompanion copyWith({
    Value<String>? syllabusItemId,
    Value<int>? stageIndex,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProgressCompanion(
      syllabusItemId: syllabusItemId ?? this.syllabusItemId,
      stageIndex: stageIndex ?? this.stageIndex,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syllabusItemId.present) {
      map['syllabus_item_id'] = Variable<String>(syllabusItemId.value);
    }
    if (stageIndex.present) {
      map['stage_index'] = Variable<int>(stageIndex.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressCompanion(')
          ..write('syllabusItemId: $syllabusItemId, ')
          ..write('stageIndex: $stageIndex, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttemptsTable extends Attempts
    with TableInfo<$AttemptsTable, AttemptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _examConfigMeta = const VerificationMeta(
    'examConfig',
  );
  @override
  late final GeneratedColumn<String> examConfig = GeneratedColumn<String>(
    'exam_config',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceLabelMeta = const VerificationMeta(
    'sourceLabel',
  );
  @override
  late final GeneratedColumn<String> sourceLabel = GeneratedColumn<String>(
    'source_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sittingLabelMeta = const VerificationMeta(
    'sittingLabel',
  );
  @override
  late final GeneratedColumn<String> sittingLabel = GeneratedColumn<String>(
    'sitting_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windowMinMeta = const VerificationMeta(
    'windowMin',
  );
  @override
  late final GeneratedColumn<int> windowMin = GeneratedColumn<int>(
    'window_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawScoreMeta = const VerificationMeta(
    'rawScore',
  );
  @override
  late final GeneratedColumn<double> rawScore = GeneratedColumn<double>(
    'raw_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxScoreMeta = const VerificationMeta(
    'maxScore',
  );
  @override
  late final GeneratedColumn<double> maxScore = GeneratedColumn<double>(
    'max_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultsJsonMeta = const VerificationMeta(
    'resultsJson',
  );
  @override
  late final GeneratedColumn<String> resultsJson = GeneratedColumn<String>(
    'results_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryJsonMeta = const VerificationMeta(
    'summaryJson',
  );
  @override
  late final GeneratedColumn<String> summaryJson = GeneratedColumn<String>(
    'summary_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    examConfig,
    sourceLabel,
    sittingLabel,
    kind,
    durationMin,
    windowMin,
    startedAt,
    finishedAt,
    rawScore,
    maxScore,
    resultsJson,
    summaryJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttemptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exam_config')) {
      context.handle(
        _examConfigMeta,
        examConfig.isAcceptableOrUnknown(data['exam_config']!, _examConfigMeta),
      );
    } else if (isInserting) {
      context.missing(_examConfigMeta);
    }
    if (data.containsKey('source_label')) {
      context.handle(
        _sourceLabelMeta,
        sourceLabel.isAcceptableOrUnknown(
          data['source_label']!,
          _sourceLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceLabelMeta);
    }
    if (data.containsKey('sitting_label')) {
      context.handle(
        _sittingLabelMeta,
        sittingLabel.isAcceptableOrUnknown(
          data['sitting_label']!,
          _sittingLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sittingLabelMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinMeta);
    }
    if (data.containsKey('window_min')) {
      context.handle(
        _windowMinMeta,
        windowMin.isAcceptableOrUnknown(data['window_min']!, _windowMinMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('raw_score')) {
      context.handle(
        _rawScoreMeta,
        rawScore.isAcceptableOrUnknown(data['raw_score']!, _rawScoreMeta),
      );
    }
    if (data.containsKey('max_score')) {
      context.handle(
        _maxScoreMeta,
        maxScore.isAcceptableOrUnknown(data['max_score']!, _maxScoreMeta),
      );
    } else if (isInserting) {
      context.missing(_maxScoreMeta);
    }
    if (data.containsKey('results_json')) {
      context.handle(
        _resultsJsonMeta,
        resultsJson.isAcceptableOrUnknown(
          data['results_json']!,
          _resultsJsonMeta,
        ),
      );
    }
    if (data.containsKey('summary_json')) {
      context.handle(
        _summaryJsonMeta,
        summaryJson.isAcceptableOrUnknown(
          data['summary_json']!,
          _summaryJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttemptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttemptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      examConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_config'],
      )!,
      sourceLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_label'],
      )!,
      sittingLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sitting_label'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      )!,
      windowMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}window_min'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      rawScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}raw_score'],
      ),
      maxScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_score'],
      )!,
      resultsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}results_json'],
      ),
      summaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AttemptsTable createAlias(String alias) {
    return $AttemptsTable(attachedDatabase, alias);
  }
}

class AttemptRow extends DataClass implements Insertable<AttemptRow> {
  final int id;
  final String examConfig;
  final String sourceLabel;
  final String sittingLabel;
  final String kind;
  final int durationMin;
  final int? windowMin;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final double? rawScore;
  final double maxScore;
  final String? resultsJson;
  final String? summaryJson;
  final DateTime createdAt;
  const AttemptRow({
    required this.id,
    required this.examConfig,
    required this.sourceLabel,
    required this.sittingLabel,
    required this.kind,
    required this.durationMin,
    this.windowMin,
    required this.startedAt,
    this.finishedAt,
    this.rawScore,
    required this.maxScore,
    this.resultsJson,
    this.summaryJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exam_config'] = Variable<String>(examConfig);
    map['source_label'] = Variable<String>(sourceLabel);
    map['sitting_label'] = Variable<String>(sittingLabel);
    map['kind'] = Variable<String>(kind);
    map['duration_min'] = Variable<int>(durationMin);
    if (!nullToAbsent || windowMin != null) {
      map['window_min'] = Variable<int>(windowMin);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    if (!nullToAbsent || rawScore != null) {
      map['raw_score'] = Variable<double>(rawScore);
    }
    map['max_score'] = Variable<double>(maxScore);
    if (!nullToAbsent || resultsJson != null) {
      map['results_json'] = Variable<String>(resultsJson);
    }
    if (!nullToAbsent || summaryJson != null) {
      map['summary_json'] = Variable<String>(summaryJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttemptsCompanion toCompanion(bool nullToAbsent) {
    return AttemptsCompanion(
      id: Value(id),
      examConfig: Value(examConfig),
      sourceLabel: Value(sourceLabel),
      sittingLabel: Value(sittingLabel),
      kind: Value(kind),
      durationMin: Value(durationMin),
      windowMin: windowMin == null && nullToAbsent
          ? const Value.absent()
          : Value(windowMin),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      rawScore: rawScore == null && nullToAbsent
          ? const Value.absent()
          : Value(rawScore),
      maxScore: Value(maxScore),
      resultsJson: resultsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(resultsJson),
      summaryJson: summaryJson == null && nullToAbsent
          ? const Value.absent()
          : Value(summaryJson),
      createdAt: Value(createdAt),
    );
  }

  factory AttemptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttemptRow(
      id: serializer.fromJson<int>(json['id']),
      examConfig: serializer.fromJson<String>(json['examConfig']),
      sourceLabel: serializer.fromJson<String>(json['sourceLabel']),
      sittingLabel: serializer.fromJson<String>(json['sittingLabel']),
      kind: serializer.fromJson<String>(json['kind']),
      durationMin: serializer.fromJson<int>(json['durationMin']),
      windowMin: serializer.fromJson<int?>(json['windowMin']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      rawScore: serializer.fromJson<double?>(json['rawScore']),
      maxScore: serializer.fromJson<double>(json['maxScore']),
      resultsJson: serializer.fromJson<String?>(json['resultsJson']),
      summaryJson: serializer.fromJson<String?>(json['summaryJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'examConfig': serializer.toJson<String>(examConfig),
      'sourceLabel': serializer.toJson<String>(sourceLabel),
      'sittingLabel': serializer.toJson<String>(sittingLabel),
      'kind': serializer.toJson<String>(kind),
      'durationMin': serializer.toJson<int>(durationMin),
      'windowMin': serializer.toJson<int?>(windowMin),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'rawScore': serializer.toJson<double?>(rawScore),
      'maxScore': serializer.toJson<double>(maxScore),
      'resultsJson': serializer.toJson<String?>(resultsJson),
      'summaryJson': serializer.toJson<String?>(summaryJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AttemptRow copyWith({
    int? id,
    String? examConfig,
    String? sourceLabel,
    String? sittingLabel,
    String? kind,
    int? durationMin,
    Value<int?> windowMin = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> finishedAt = const Value.absent(),
    Value<double?> rawScore = const Value.absent(),
    double? maxScore,
    Value<String?> resultsJson = const Value.absent(),
    Value<String?> summaryJson = const Value.absent(),
    DateTime? createdAt,
  }) => AttemptRow(
    id: id ?? this.id,
    examConfig: examConfig ?? this.examConfig,
    sourceLabel: sourceLabel ?? this.sourceLabel,
    sittingLabel: sittingLabel ?? this.sittingLabel,
    kind: kind ?? this.kind,
    durationMin: durationMin ?? this.durationMin,
    windowMin: windowMin.present ? windowMin.value : this.windowMin,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    rawScore: rawScore.present ? rawScore.value : this.rawScore,
    maxScore: maxScore ?? this.maxScore,
    resultsJson: resultsJson.present ? resultsJson.value : this.resultsJson,
    summaryJson: summaryJson.present ? summaryJson.value : this.summaryJson,
    createdAt: createdAt ?? this.createdAt,
  );
  AttemptRow copyWithCompanion(AttemptsCompanion data) {
    return AttemptRow(
      id: data.id.present ? data.id.value : this.id,
      examConfig: data.examConfig.present
          ? data.examConfig.value
          : this.examConfig,
      sourceLabel: data.sourceLabel.present
          ? data.sourceLabel.value
          : this.sourceLabel,
      sittingLabel: data.sittingLabel.present
          ? data.sittingLabel.value
          : this.sittingLabel,
      kind: data.kind.present ? data.kind.value : this.kind,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      windowMin: data.windowMin.present ? data.windowMin.value : this.windowMin,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      rawScore: data.rawScore.present ? data.rawScore.value : this.rawScore,
      maxScore: data.maxScore.present ? data.maxScore.value : this.maxScore,
      resultsJson: data.resultsJson.present
          ? data.resultsJson.value
          : this.resultsJson,
      summaryJson: data.summaryJson.present
          ? data.summaryJson.value
          : this.summaryJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttemptRow(')
          ..write('id: $id, ')
          ..write('examConfig: $examConfig, ')
          ..write('sourceLabel: $sourceLabel, ')
          ..write('sittingLabel: $sittingLabel, ')
          ..write('kind: $kind, ')
          ..write('durationMin: $durationMin, ')
          ..write('windowMin: $windowMin, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rawScore: $rawScore, ')
          ..write('maxScore: $maxScore, ')
          ..write('resultsJson: $resultsJson, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    examConfig,
    sourceLabel,
    sittingLabel,
    kind,
    durationMin,
    windowMin,
    startedAt,
    finishedAt,
    rawScore,
    maxScore,
    resultsJson,
    summaryJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttemptRow &&
          other.id == this.id &&
          other.examConfig == this.examConfig &&
          other.sourceLabel == this.sourceLabel &&
          other.sittingLabel == this.sittingLabel &&
          other.kind == this.kind &&
          other.durationMin == this.durationMin &&
          other.windowMin == this.windowMin &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.rawScore == this.rawScore &&
          other.maxScore == this.maxScore &&
          other.resultsJson == this.resultsJson &&
          other.summaryJson == this.summaryJson &&
          other.createdAt == this.createdAt);
}

class AttemptsCompanion extends UpdateCompanion<AttemptRow> {
  final Value<int> id;
  final Value<String> examConfig;
  final Value<String> sourceLabel;
  final Value<String> sittingLabel;
  final Value<String> kind;
  final Value<int> durationMin;
  final Value<int?> windowMin;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<double?> rawScore;
  final Value<double> maxScore;
  final Value<String?> resultsJson;
  final Value<String?> summaryJson;
  final Value<DateTime> createdAt;
  const AttemptsCompanion({
    this.id = const Value.absent(),
    this.examConfig = const Value.absent(),
    this.sourceLabel = const Value.absent(),
    this.sittingLabel = const Value.absent(),
    this.kind = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.windowMin = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rawScore = const Value.absent(),
    this.maxScore = const Value.absent(),
    this.resultsJson = const Value.absent(),
    this.summaryJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AttemptsCompanion.insert({
    this.id = const Value.absent(),
    required String examConfig,
    required String sourceLabel,
    required String sittingLabel,
    required String kind,
    required int durationMin,
    this.windowMin = const Value.absent(),
    required DateTime startedAt,
    this.finishedAt = const Value.absent(),
    this.rawScore = const Value.absent(),
    required double maxScore,
    this.resultsJson = const Value.absent(),
    this.summaryJson = const Value.absent(),
    required DateTime createdAt,
  }) : examConfig = Value(examConfig),
       sourceLabel = Value(sourceLabel),
       sittingLabel = Value(sittingLabel),
       kind = Value(kind),
       durationMin = Value(durationMin),
       startedAt = Value(startedAt),
       maxScore = Value(maxScore),
       createdAt = Value(createdAt);
  static Insertable<AttemptRow> custom({
    Expression<int>? id,
    Expression<String>? examConfig,
    Expression<String>? sourceLabel,
    Expression<String>? sittingLabel,
    Expression<String>? kind,
    Expression<int>? durationMin,
    Expression<int>? windowMin,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<double>? rawScore,
    Expression<double>? maxScore,
    Expression<String>? resultsJson,
    Expression<String>? summaryJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (examConfig != null) 'exam_config': examConfig,
      if (sourceLabel != null) 'source_label': sourceLabel,
      if (sittingLabel != null) 'sitting_label': sittingLabel,
      if (kind != null) 'kind': kind,
      if (durationMin != null) 'duration_min': durationMin,
      if (windowMin != null) 'window_min': windowMin,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rawScore != null) 'raw_score': rawScore,
      if (maxScore != null) 'max_score': maxScore,
      if (resultsJson != null) 'results_json': resultsJson,
      if (summaryJson != null) 'summary_json': summaryJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AttemptsCompanion copyWith({
    Value<int>? id,
    Value<String>? examConfig,
    Value<String>? sourceLabel,
    Value<String>? sittingLabel,
    Value<String>? kind,
    Value<int>? durationMin,
    Value<int?>? windowMin,
    Value<DateTime>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<double?>? rawScore,
    Value<double>? maxScore,
    Value<String?>? resultsJson,
    Value<String?>? summaryJson,
    Value<DateTime>? createdAt,
  }) {
    return AttemptsCompanion(
      id: id ?? this.id,
      examConfig: examConfig ?? this.examConfig,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      sittingLabel: sittingLabel ?? this.sittingLabel,
      kind: kind ?? this.kind,
      durationMin: durationMin ?? this.durationMin,
      windowMin: windowMin ?? this.windowMin,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rawScore: rawScore ?? this.rawScore,
      maxScore: maxScore ?? this.maxScore,
      resultsJson: resultsJson ?? this.resultsJson,
      summaryJson: summaryJson ?? this.summaryJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (examConfig.present) {
      map['exam_config'] = Variable<String>(examConfig.value);
    }
    if (sourceLabel.present) {
      map['source_label'] = Variable<String>(sourceLabel.value);
    }
    if (sittingLabel.present) {
      map['sitting_label'] = Variable<String>(sittingLabel.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (windowMin.present) {
      map['window_min'] = Variable<int>(windowMin.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (rawScore.present) {
      map['raw_score'] = Variable<double>(rawScore.value);
    }
    if (maxScore.present) {
      map['max_score'] = Variable<double>(maxScore.value);
    }
    if (resultsJson.present) {
      map['results_json'] = Variable<String>(resultsJson.value);
    }
    if (summaryJson.present) {
      map['summary_json'] = Variable<String>(summaryJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsCompanion(')
          ..write('id: $id, ')
          ..write('examConfig: $examConfig, ')
          ..write('sourceLabel: $sourceLabel, ')
          ..write('sittingLabel: $sittingLabel, ')
          ..write('kind: $kind, ')
          ..write('durationMin: $durationMin, ')
          ..write('windowMin: $windowMin, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rawScore: $rawScore, ')
          ..write('maxScore: $maxScore, ')
          ..write('resultsJson: $resultsJson, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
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
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String valueJson;
  final DateTime updatedAt;
  const SettingRow({
    required this.key,
    required this.valueJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SettingRow copyWith({String? key, String? valueJson, DateTime? updatedAt}) =>
      SettingRow(
        key: key ?? this.key,
        valueJson: valueJson ?? this.valueJson,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.valueJson == this.valueJson &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String valueJson,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson),
       updatedAt = Value(updatedAt);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntitlementTable extends Entitlement
    with TableInfo<$EntitlementTable, EntitlementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntitlementTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _premiumEnabledMeta = const VerificationMeta(
    'premiumEnabled',
  );
  @override
  late final GeneratedColumn<bool> premiumEnabled = GeneratedColumn<bool>(
    'premium_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("premium_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _oneTimeUnlockOwnedMeta =
      const VerificationMeta('oneTimeUnlockOwned');
  @override
  late final GeneratedColumn<bool> oneTimeUnlockOwned = GeneratedColumn<bool>(
    'one_time_unlock_owned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("one_time_unlock_owned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstInstallAtMeta = const VerificationMeta(
    'firstInstallAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstInstallAt =
      GeneratedColumn<DateTime>(
        'first_install_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _cohortFlagMeta = const VerificationMeta(
    'cohortFlag',
  );
  @override
  late final GeneratedColumn<String> cohortFlag = GeneratedColumn<String>(
    'cohort_flag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('v1.0'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    premiumEnabled,
    oneTimeUnlockOwned,
    firstInstallAt,
    cohortFlag,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entitlement';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntitlementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('premium_enabled')) {
      context.handle(
        _premiumEnabledMeta,
        premiumEnabled.isAcceptableOrUnknown(
          data['premium_enabled']!,
          _premiumEnabledMeta,
        ),
      );
    }
    if (data.containsKey('one_time_unlock_owned')) {
      context.handle(
        _oneTimeUnlockOwnedMeta,
        oneTimeUnlockOwned.isAcceptableOrUnknown(
          data['one_time_unlock_owned']!,
          _oneTimeUnlockOwnedMeta,
        ),
      );
    }
    if (data.containsKey('first_install_at')) {
      context.handle(
        _firstInstallAtMeta,
        firstInstallAt.isAcceptableOrUnknown(
          data['first_install_at']!,
          _firstInstallAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstInstallAtMeta);
    }
    if (data.containsKey('cohort_flag')) {
      context.handle(
        _cohortFlagMeta,
        cohortFlag.isAcceptableOrUnknown(data['cohort_flag']!, _cohortFlagMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntitlementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntitlementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      premiumEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}premium_enabled'],
      )!,
      oneTimeUnlockOwned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}one_time_unlock_owned'],
      )!,
      firstInstallAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_install_at'],
      )!,
      cohortFlag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cohort_flag'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EntitlementTable createAlias(String alias) {
    return $EntitlementTable(attachedDatabase, alias);
  }
}

class EntitlementRow extends DataClass implements Insertable<EntitlementRow> {
  final int id;
  final bool premiumEnabled;
  final bool oneTimeUnlockOwned;
  final DateTime firstInstallAt;
  final String cohortFlag;
  final DateTime updatedAt;
  const EntitlementRow({
    required this.id,
    required this.premiumEnabled,
    required this.oneTimeUnlockOwned,
    required this.firstInstallAt,
    required this.cohortFlag,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['premium_enabled'] = Variable<bool>(premiumEnabled);
    map['one_time_unlock_owned'] = Variable<bool>(oneTimeUnlockOwned);
    map['first_install_at'] = Variable<DateTime>(firstInstallAt);
    map['cohort_flag'] = Variable<String>(cohortFlag);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EntitlementCompanion toCompanion(bool nullToAbsent) {
    return EntitlementCompanion(
      id: Value(id),
      premiumEnabled: Value(premiumEnabled),
      oneTimeUnlockOwned: Value(oneTimeUnlockOwned),
      firstInstallAt: Value(firstInstallAt),
      cohortFlag: Value(cohortFlag),
      updatedAt: Value(updatedAt),
    );
  }

  factory EntitlementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntitlementRow(
      id: serializer.fromJson<int>(json['id']),
      premiumEnabled: serializer.fromJson<bool>(json['premiumEnabled']),
      oneTimeUnlockOwned: serializer.fromJson<bool>(json['oneTimeUnlockOwned']),
      firstInstallAt: serializer.fromJson<DateTime>(json['firstInstallAt']),
      cohortFlag: serializer.fromJson<String>(json['cohortFlag']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'premiumEnabled': serializer.toJson<bool>(premiumEnabled),
      'oneTimeUnlockOwned': serializer.toJson<bool>(oneTimeUnlockOwned),
      'firstInstallAt': serializer.toJson<DateTime>(firstInstallAt),
      'cohortFlag': serializer.toJson<String>(cohortFlag),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  EntitlementRow copyWith({
    int? id,
    bool? premiumEnabled,
    bool? oneTimeUnlockOwned,
    DateTime? firstInstallAt,
    String? cohortFlag,
    DateTime? updatedAt,
  }) => EntitlementRow(
    id: id ?? this.id,
    premiumEnabled: premiumEnabled ?? this.premiumEnabled,
    oneTimeUnlockOwned: oneTimeUnlockOwned ?? this.oneTimeUnlockOwned,
    firstInstallAt: firstInstallAt ?? this.firstInstallAt,
    cohortFlag: cohortFlag ?? this.cohortFlag,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EntitlementRow copyWithCompanion(EntitlementCompanion data) {
    return EntitlementRow(
      id: data.id.present ? data.id.value : this.id,
      premiumEnabled: data.premiumEnabled.present
          ? data.premiumEnabled.value
          : this.premiumEnabled,
      oneTimeUnlockOwned: data.oneTimeUnlockOwned.present
          ? data.oneTimeUnlockOwned.value
          : this.oneTimeUnlockOwned,
      firstInstallAt: data.firstInstallAt.present
          ? data.firstInstallAt.value
          : this.firstInstallAt,
      cohortFlag: data.cohortFlag.present
          ? data.cohortFlag.value
          : this.cohortFlag,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntitlementRow(')
          ..write('id: $id, ')
          ..write('premiumEnabled: $premiumEnabled, ')
          ..write('oneTimeUnlockOwned: $oneTimeUnlockOwned, ')
          ..write('firstInstallAt: $firstInstallAt, ')
          ..write('cohortFlag: $cohortFlag, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    premiumEnabled,
    oneTimeUnlockOwned,
    firstInstallAt,
    cohortFlag,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntitlementRow &&
          other.id == this.id &&
          other.premiumEnabled == this.premiumEnabled &&
          other.oneTimeUnlockOwned == this.oneTimeUnlockOwned &&
          other.firstInstallAt == this.firstInstallAt &&
          other.cohortFlag == this.cohortFlag &&
          other.updatedAt == this.updatedAt);
}

class EntitlementCompanion extends UpdateCompanion<EntitlementRow> {
  final Value<int> id;
  final Value<bool> premiumEnabled;
  final Value<bool> oneTimeUnlockOwned;
  final Value<DateTime> firstInstallAt;
  final Value<String> cohortFlag;
  final Value<DateTime> updatedAt;
  const EntitlementCompanion({
    this.id = const Value.absent(),
    this.premiumEnabled = const Value.absent(),
    this.oneTimeUnlockOwned = const Value.absent(),
    this.firstInstallAt = const Value.absent(),
    this.cohortFlag = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  EntitlementCompanion.insert({
    this.id = const Value.absent(),
    this.premiumEnabled = const Value.absent(),
    this.oneTimeUnlockOwned = const Value.absent(),
    required DateTime firstInstallAt,
    this.cohortFlag = const Value.absent(),
    required DateTime updatedAt,
  }) : firstInstallAt = Value(firstInstallAt),
       updatedAt = Value(updatedAt);
  static Insertable<EntitlementRow> custom({
    Expression<int>? id,
    Expression<bool>? premiumEnabled,
    Expression<bool>? oneTimeUnlockOwned,
    Expression<DateTime>? firstInstallAt,
    Expression<String>? cohortFlag,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (premiumEnabled != null) 'premium_enabled': premiumEnabled,
      if (oneTimeUnlockOwned != null)
        'one_time_unlock_owned': oneTimeUnlockOwned,
      if (firstInstallAt != null) 'first_install_at': firstInstallAt,
      if (cohortFlag != null) 'cohort_flag': cohortFlag,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  EntitlementCompanion copyWith({
    Value<int>? id,
    Value<bool>? premiumEnabled,
    Value<bool>? oneTimeUnlockOwned,
    Value<DateTime>? firstInstallAt,
    Value<String>? cohortFlag,
    Value<DateTime>? updatedAt,
  }) {
    return EntitlementCompanion(
      id: id ?? this.id,
      premiumEnabled: premiumEnabled ?? this.premiumEnabled,
      oneTimeUnlockOwned: oneTimeUnlockOwned ?? this.oneTimeUnlockOwned,
      firstInstallAt: firstInstallAt ?? this.firstInstallAt,
      cohortFlag: cohortFlag ?? this.cohortFlag,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (premiumEnabled.present) {
      map['premium_enabled'] = Variable<bool>(premiumEnabled.value);
    }
    if (oneTimeUnlockOwned.present) {
      map['one_time_unlock_owned'] = Variable<bool>(oneTimeUnlockOwned.value);
    }
    if (firstInstallAt.present) {
      map['first_install_at'] = Variable<DateTime>(firstInstallAt.value);
    }
    if (cohortFlag.present) {
      map['cohort_flag'] = Variable<String>(cohortFlag.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntitlementCompanion(')
          ..write('id: $id, ')
          ..write('premiumEnabled: $premiumEnabled, ')
          ..write('oneTimeUnlockOwned: $oneTimeUnlockOwned, ')
          ..write('firstInstallAt: $firstInstallAt, ')
          ..write('cohortFlag: $cohortFlag, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $QuestionsTable extends Questions
    with TableInfo<$QuestionsTable, QuestionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examMeta = const VerificationMeta('exam');
  @override
  late final GeneratedColumn<String> exam = GeneratedColumn<String>(
    'exam',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examMaskMeta = const VerificationMeta(
    'examMask',
  );
  @override
  late final GeneratedColumn<int> examMask = GeneratedColumn<int>(
    'exam_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stemJsonMeta = const VerificationMeta(
    'stemJson',
  );
  @override
  late final GeneratedColumn<String> stemJson = GeneratedColumn<String>(
    'stem_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _answerJsonMeta = const VerificationMeta(
    'answerJson',
  );
  @override
  late final GeneratedColumn<String> answerJson = GeneratedColumn<String>(
    'answer_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _solutionJsonMeta = const VerificationMeta(
    'solutionJson',
  );
  @override
  late final GeneratedColumn<String> solutionJson = GeneratedColumn<String>(
    'solution_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('original'),
  );
  static const VerificationMeta _isParametricMeta = const VerificationMeta(
    'isParametric',
  );
  @override
  late final GeneratedColumn<bool> isParametric = GeneratedColumn<bool>(
    'is_parametric',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_parametric" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('published'),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _canonicalHashMeta = const VerificationMeta(
    'canonicalHash',
  );
  @override
  late final GeneratedColumn<String> canonicalHash = GeneratedColumn<String>(
    'canonical_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _randomKeyMeta = const VerificationMeta(
    'randomKey',
  );
  @override
  late final GeneratedColumn<int> randomKey = GeneratedColumn<int>(
    'random_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exam,
    examMask,
    subject,
    chapterId,
    topicId,
    conceptId,
    type,
    difficulty,
    stemJson,
    optionsJson,
    answerJson,
    solutionJson,
    explanation,
    tagsJson,
    source,
    isParametric,
    templateId,
    parentId,
    status,
    version,
    canonicalHash,
    randomKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exam')) {
      context.handle(
        _examMeta,
        exam.isAcceptableOrUnknown(data['exam']!, _examMeta),
      );
    } else if (isInserting) {
      context.missing(_examMeta);
    }
    if (data.containsKey('exam_mask')) {
      context.handle(
        _examMaskMeta,
        examMask.isAcceptableOrUnknown(data['exam_mask']!, _examMaskMeta),
      );
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('stem_json')) {
      context.handle(
        _stemJsonMeta,
        stemJson.isAcceptableOrUnknown(data['stem_json']!, _stemJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_stemJsonMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('answer_json')) {
      context.handle(
        _answerJsonMeta,
        answerJson.isAcceptableOrUnknown(data['answer_json']!, _answerJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_answerJsonMeta);
    }
    if (data.containsKey('solution_json')) {
      context.handle(
        _solutionJsonMeta,
        solutionJson.isAcceptableOrUnknown(
          data['solution_json']!,
          _solutionJsonMeta,
        ),
      );
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('is_parametric')) {
      context.handle(
        _isParametricMeta,
        isParametric.isAcceptableOrUnknown(
          data['is_parametric']!,
          _isParametricMeta,
        ),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('canonical_hash')) {
      context.handle(
        _canonicalHashMeta,
        canonicalHash.isAcceptableOrUnknown(
          data['canonical_hash']!,
          _canonicalHashMeta,
        ),
      );
    }
    if (data.containsKey('random_key')) {
      context.handle(
        _randomKeyMeta,
        randomKey.isAcceptableOrUnknown(data['random_key']!, _randomKeyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      exam: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam'],
      )!,
      examMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_mask'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      ),
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty'],
      )!,
      stemJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stem_json'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      ),
      answerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer_json'],
      )!,
      solutionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}solution_json'],
      ),
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      isParametric: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_parametric'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      ),
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      canonicalHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_hash'],
      ),
      randomKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}random_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QuestionsTable createAlias(String alias) {
    return $QuestionsTable(attachedDatabase, alias);
  }
}

class QuestionRow extends DataClass implements Insertable<QuestionRow> {
  final String id;
  final String exam;
  final int examMask;
  final String subject;
  final String chapterId;
  final String? topicId;
  final String? conceptId;
  final String type;
  final int difficulty;
  final String stemJson;
  final String? optionsJson;
  final String answerJson;
  final String? solutionJson;
  final String? explanation;
  final String tagsJson;
  final String source;
  final bool isParametric;
  final String? templateId;
  final String? parentId;
  final String status;
  final int version;
  final String? canonicalHash;
  final int randomKey;
  final DateTime createdAt;
  const QuestionRow({
    required this.id,
    required this.exam,
    required this.examMask,
    required this.subject,
    required this.chapterId,
    this.topicId,
    this.conceptId,
    required this.type,
    required this.difficulty,
    required this.stemJson,
    this.optionsJson,
    required this.answerJson,
    this.solutionJson,
    this.explanation,
    required this.tagsJson,
    required this.source,
    required this.isParametric,
    this.templateId,
    this.parentId,
    required this.status,
    required this.version,
    this.canonicalHash,
    required this.randomKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['exam'] = Variable<String>(exam);
    map['exam_mask'] = Variable<int>(examMask);
    map['subject'] = Variable<String>(subject);
    map['chapter_id'] = Variable<String>(chapterId);
    if (!nullToAbsent || topicId != null) {
      map['topic_id'] = Variable<String>(topicId);
    }
    if (!nullToAbsent || conceptId != null) {
      map['concept_id'] = Variable<String>(conceptId);
    }
    map['type'] = Variable<String>(type);
    map['difficulty'] = Variable<int>(difficulty);
    map['stem_json'] = Variable<String>(stemJson);
    if (!nullToAbsent || optionsJson != null) {
      map['options_json'] = Variable<String>(optionsJson);
    }
    map['answer_json'] = Variable<String>(answerJson);
    if (!nullToAbsent || solutionJson != null) {
      map['solution_json'] = Variable<String>(solutionJson);
    }
    if (!nullToAbsent || explanation != null) {
      map['explanation'] = Variable<String>(explanation);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    map['source'] = Variable<String>(source);
    map['is_parametric'] = Variable<bool>(isParametric);
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<String>(templateId);
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['status'] = Variable<String>(status);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || canonicalHash != null) {
      map['canonical_hash'] = Variable<String>(canonicalHash);
    }
    map['random_key'] = Variable<int>(randomKey);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  QuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuestionsCompanion(
      id: Value(id),
      exam: Value(exam),
      examMask: Value(examMask),
      subject: Value(subject),
      chapterId: Value(chapterId),
      topicId: topicId == null && nullToAbsent
          ? const Value.absent()
          : Value(topicId),
      conceptId: conceptId == null && nullToAbsent
          ? const Value.absent()
          : Value(conceptId),
      type: Value(type),
      difficulty: Value(difficulty),
      stemJson: Value(stemJson),
      optionsJson: optionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(optionsJson),
      answerJson: Value(answerJson),
      solutionJson: solutionJson == null && nullToAbsent
          ? const Value.absent()
          : Value(solutionJson),
      explanation: explanation == null && nullToAbsent
          ? const Value.absent()
          : Value(explanation),
      tagsJson: Value(tagsJson),
      source: Value(source),
      isParametric: Value(isParametric),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      status: Value(status),
      version: Value(version),
      canonicalHash: canonicalHash == null && nullToAbsent
          ? const Value.absent()
          : Value(canonicalHash),
      randomKey: Value(randomKey),
      createdAt: Value(createdAt),
    );
  }

  factory QuestionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionRow(
      id: serializer.fromJson<String>(json['id']),
      exam: serializer.fromJson<String>(json['exam']),
      examMask: serializer.fromJson<int>(json['examMask']),
      subject: serializer.fromJson<String>(json['subject']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      topicId: serializer.fromJson<String?>(json['topicId']),
      conceptId: serializer.fromJson<String?>(json['conceptId']),
      type: serializer.fromJson<String>(json['type']),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      stemJson: serializer.fromJson<String>(json['stemJson']),
      optionsJson: serializer.fromJson<String?>(json['optionsJson']),
      answerJson: serializer.fromJson<String>(json['answerJson']),
      solutionJson: serializer.fromJson<String?>(json['solutionJson']),
      explanation: serializer.fromJson<String?>(json['explanation']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      source: serializer.fromJson<String>(json['source']),
      isParametric: serializer.fromJson<bool>(json['isParametric']),
      templateId: serializer.fromJson<String?>(json['templateId']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      status: serializer.fromJson<String>(json['status']),
      version: serializer.fromJson<int>(json['version']),
      canonicalHash: serializer.fromJson<String?>(json['canonicalHash']),
      randomKey: serializer.fromJson<int>(json['randomKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'exam': serializer.toJson<String>(exam),
      'examMask': serializer.toJson<int>(examMask),
      'subject': serializer.toJson<String>(subject),
      'chapterId': serializer.toJson<String>(chapterId),
      'topicId': serializer.toJson<String?>(topicId),
      'conceptId': serializer.toJson<String?>(conceptId),
      'type': serializer.toJson<String>(type),
      'difficulty': serializer.toJson<int>(difficulty),
      'stemJson': serializer.toJson<String>(stemJson),
      'optionsJson': serializer.toJson<String?>(optionsJson),
      'answerJson': serializer.toJson<String>(answerJson),
      'solutionJson': serializer.toJson<String?>(solutionJson),
      'explanation': serializer.toJson<String?>(explanation),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'source': serializer.toJson<String>(source),
      'isParametric': serializer.toJson<bool>(isParametric),
      'templateId': serializer.toJson<String?>(templateId),
      'parentId': serializer.toJson<String?>(parentId),
      'status': serializer.toJson<String>(status),
      'version': serializer.toJson<int>(version),
      'canonicalHash': serializer.toJson<String?>(canonicalHash),
      'randomKey': serializer.toJson<int>(randomKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  QuestionRow copyWith({
    String? id,
    String? exam,
    int? examMask,
    String? subject,
    String? chapterId,
    Value<String?> topicId = const Value.absent(),
    Value<String?> conceptId = const Value.absent(),
    String? type,
    int? difficulty,
    String? stemJson,
    Value<String?> optionsJson = const Value.absent(),
    String? answerJson,
    Value<String?> solutionJson = const Value.absent(),
    Value<String?> explanation = const Value.absent(),
    String? tagsJson,
    String? source,
    bool? isParametric,
    Value<String?> templateId = const Value.absent(),
    Value<String?> parentId = const Value.absent(),
    String? status,
    int? version,
    Value<String?> canonicalHash = const Value.absent(),
    int? randomKey,
    DateTime? createdAt,
  }) => QuestionRow(
    id: id ?? this.id,
    exam: exam ?? this.exam,
    examMask: examMask ?? this.examMask,
    subject: subject ?? this.subject,
    chapterId: chapterId ?? this.chapterId,
    topicId: topicId.present ? topicId.value : this.topicId,
    conceptId: conceptId.present ? conceptId.value : this.conceptId,
    type: type ?? this.type,
    difficulty: difficulty ?? this.difficulty,
    stemJson: stemJson ?? this.stemJson,
    optionsJson: optionsJson.present ? optionsJson.value : this.optionsJson,
    answerJson: answerJson ?? this.answerJson,
    solutionJson: solutionJson.present ? solutionJson.value : this.solutionJson,
    explanation: explanation.present ? explanation.value : this.explanation,
    tagsJson: tagsJson ?? this.tagsJson,
    source: source ?? this.source,
    isParametric: isParametric ?? this.isParametric,
    templateId: templateId.present ? templateId.value : this.templateId,
    parentId: parentId.present ? parentId.value : this.parentId,
    status: status ?? this.status,
    version: version ?? this.version,
    canonicalHash: canonicalHash.present
        ? canonicalHash.value
        : this.canonicalHash,
    randomKey: randomKey ?? this.randomKey,
    createdAt: createdAt ?? this.createdAt,
  );
  QuestionRow copyWithCompanion(QuestionsCompanion data) {
    return QuestionRow(
      id: data.id.present ? data.id.value : this.id,
      exam: data.exam.present ? data.exam.value : this.exam,
      examMask: data.examMask.present ? data.examMask.value : this.examMask,
      subject: data.subject.present ? data.subject.value : this.subject,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      type: data.type.present ? data.type.value : this.type,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      stemJson: data.stemJson.present ? data.stemJson.value : this.stemJson,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      answerJson: data.answerJson.present
          ? data.answerJson.value
          : this.answerJson,
      solutionJson: data.solutionJson.present
          ? data.solutionJson.value
          : this.solutionJson,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      source: data.source.present ? data.source.value : this.source,
      isParametric: data.isParametric.present
          ? data.isParametric.value
          : this.isParametric,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      status: data.status.present ? data.status.value : this.status,
      version: data.version.present ? data.version.value : this.version,
      canonicalHash: data.canonicalHash.present
          ? data.canonicalHash.value
          : this.canonicalHash,
      randomKey: data.randomKey.present ? data.randomKey.value : this.randomKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionRow(')
          ..write('id: $id, ')
          ..write('exam: $exam, ')
          ..write('examMask: $examMask, ')
          ..write('subject: $subject, ')
          ..write('chapterId: $chapterId, ')
          ..write('topicId: $topicId, ')
          ..write('conceptId: $conceptId, ')
          ..write('type: $type, ')
          ..write('difficulty: $difficulty, ')
          ..write('stemJson: $stemJson, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('answerJson: $answerJson, ')
          ..write('solutionJson: $solutionJson, ')
          ..write('explanation: $explanation, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('source: $source, ')
          ..write('isParametric: $isParametric, ')
          ..write('templateId: $templateId, ')
          ..write('parentId: $parentId, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('canonicalHash: $canonicalHash, ')
          ..write('randomKey: $randomKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    exam,
    examMask,
    subject,
    chapterId,
    topicId,
    conceptId,
    type,
    difficulty,
    stemJson,
    optionsJson,
    answerJson,
    solutionJson,
    explanation,
    tagsJson,
    source,
    isParametric,
    templateId,
    parentId,
    status,
    version,
    canonicalHash,
    randomKey,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionRow &&
          other.id == this.id &&
          other.exam == this.exam &&
          other.examMask == this.examMask &&
          other.subject == this.subject &&
          other.chapterId == this.chapterId &&
          other.topicId == this.topicId &&
          other.conceptId == this.conceptId &&
          other.type == this.type &&
          other.difficulty == this.difficulty &&
          other.stemJson == this.stemJson &&
          other.optionsJson == this.optionsJson &&
          other.answerJson == this.answerJson &&
          other.solutionJson == this.solutionJson &&
          other.explanation == this.explanation &&
          other.tagsJson == this.tagsJson &&
          other.source == this.source &&
          other.isParametric == this.isParametric &&
          other.templateId == this.templateId &&
          other.parentId == this.parentId &&
          other.status == this.status &&
          other.version == this.version &&
          other.canonicalHash == this.canonicalHash &&
          other.randomKey == this.randomKey &&
          other.createdAt == this.createdAt);
}

class QuestionsCompanion extends UpdateCompanion<QuestionRow> {
  final Value<String> id;
  final Value<String> exam;
  final Value<int> examMask;
  final Value<String> subject;
  final Value<String> chapterId;
  final Value<String?> topicId;
  final Value<String?> conceptId;
  final Value<String> type;
  final Value<int> difficulty;
  final Value<String> stemJson;
  final Value<String?> optionsJson;
  final Value<String> answerJson;
  final Value<String?> solutionJson;
  final Value<String?> explanation;
  final Value<String> tagsJson;
  final Value<String> source;
  final Value<bool> isParametric;
  final Value<String?> templateId;
  final Value<String?> parentId;
  final Value<String> status;
  final Value<int> version;
  final Value<String?> canonicalHash;
  final Value<int> randomKey;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const QuestionsCompanion({
    this.id = const Value.absent(),
    this.exam = const Value.absent(),
    this.examMask = const Value.absent(),
    this.subject = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.topicId = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.type = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.stemJson = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.answerJson = const Value.absent(),
    this.solutionJson = const Value.absent(),
    this.explanation = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.isParametric = const Value.absent(),
    this.templateId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.canonicalHash = const Value.absent(),
    this.randomKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionsCompanion.insert({
    required String id,
    required String exam,
    this.examMask = const Value.absent(),
    required String subject,
    required String chapterId,
    this.topicId = const Value.absent(),
    this.conceptId = const Value.absent(),
    required String type,
    required int difficulty,
    required String stemJson,
    this.optionsJson = const Value.absent(),
    required String answerJson,
    this.solutionJson = const Value.absent(),
    this.explanation = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.isParametric = const Value.absent(),
    this.templateId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.canonicalHash = const Value.absent(),
    this.randomKey = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       exam = Value(exam),
       subject = Value(subject),
       chapterId = Value(chapterId),
       type = Value(type),
       difficulty = Value(difficulty),
       stemJson = Value(stemJson),
       answerJson = Value(answerJson),
       createdAt = Value(createdAt);
  static Insertable<QuestionRow> custom({
    Expression<String>? id,
    Expression<String>? exam,
    Expression<int>? examMask,
    Expression<String>? subject,
    Expression<String>? chapterId,
    Expression<String>? topicId,
    Expression<String>? conceptId,
    Expression<String>? type,
    Expression<int>? difficulty,
    Expression<String>? stemJson,
    Expression<String>? optionsJson,
    Expression<String>? answerJson,
    Expression<String>? solutionJson,
    Expression<String>? explanation,
    Expression<String>? tagsJson,
    Expression<String>? source,
    Expression<bool>? isParametric,
    Expression<String>? templateId,
    Expression<String>? parentId,
    Expression<String>? status,
    Expression<int>? version,
    Expression<String>? canonicalHash,
    Expression<int>? randomKey,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exam != null) 'exam': exam,
      if (examMask != null) 'exam_mask': examMask,
      if (subject != null) 'subject': subject,
      if (chapterId != null) 'chapter_id': chapterId,
      if (topicId != null) 'topic_id': topicId,
      if (conceptId != null) 'concept_id': conceptId,
      if (type != null) 'type': type,
      if (difficulty != null) 'difficulty': difficulty,
      if (stemJson != null) 'stem_json': stemJson,
      if (optionsJson != null) 'options_json': optionsJson,
      if (answerJson != null) 'answer_json': answerJson,
      if (solutionJson != null) 'solution_json': solutionJson,
      if (explanation != null) 'explanation': explanation,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (source != null) 'source': source,
      if (isParametric != null) 'is_parametric': isParametric,
      if (templateId != null) 'template_id': templateId,
      if (parentId != null) 'parent_id': parentId,
      if (status != null) 'status': status,
      if (version != null) 'version': version,
      if (canonicalHash != null) 'canonical_hash': canonicalHash,
      if (randomKey != null) 'random_key': randomKey,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? exam,
    Value<int>? examMask,
    Value<String>? subject,
    Value<String>? chapterId,
    Value<String?>? topicId,
    Value<String?>? conceptId,
    Value<String>? type,
    Value<int>? difficulty,
    Value<String>? stemJson,
    Value<String?>? optionsJson,
    Value<String>? answerJson,
    Value<String?>? solutionJson,
    Value<String?>? explanation,
    Value<String>? tagsJson,
    Value<String>? source,
    Value<bool>? isParametric,
    Value<String?>? templateId,
    Value<String?>? parentId,
    Value<String>? status,
    Value<int>? version,
    Value<String?>? canonicalHash,
    Value<int>? randomKey,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return QuestionsCompanion(
      id: id ?? this.id,
      exam: exam ?? this.exam,
      examMask: examMask ?? this.examMask,
      subject: subject ?? this.subject,
      chapterId: chapterId ?? this.chapterId,
      topicId: topicId ?? this.topicId,
      conceptId: conceptId ?? this.conceptId,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      stemJson: stemJson ?? this.stemJson,
      optionsJson: optionsJson ?? this.optionsJson,
      answerJson: answerJson ?? this.answerJson,
      solutionJson: solutionJson ?? this.solutionJson,
      explanation: explanation ?? this.explanation,
      tagsJson: tagsJson ?? this.tagsJson,
      source: source ?? this.source,
      isParametric: isParametric ?? this.isParametric,
      templateId: templateId ?? this.templateId,
      parentId: parentId ?? this.parentId,
      status: status ?? this.status,
      version: version ?? this.version,
      canonicalHash: canonicalHash ?? this.canonicalHash,
      randomKey: randomKey ?? this.randomKey,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (exam.present) {
      map['exam'] = Variable<String>(exam.value);
    }
    if (examMask.present) {
      map['exam_mask'] = Variable<int>(examMask.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (stemJson.present) {
      map['stem_json'] = Variable<String>(stemJson.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (answerJson.present) {
      map['answer_json'] = Variable<String>(answerJson.value);
    }
    if (solutionJson.present) {
      map['solution_json'] = Variable<String>(solutionJson.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (isParametric.present) {
      map['is_parametric'] = Variable<bool>(isParametric.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (canonicalHash.present) {
      map['canonical_hash'] = Variable<String>(canonicalHash.value);
    }
    if (randomKey.present) {
      map['random_key'] = Variable<int>(randomKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsCompanion(')
          ..write('id: $id, ')
          ..write('exam: $exam, ')
          ..write('examMask: $examMask, ')
          ..write('subject: $subject, ')
          ..write('chapterId: $chapterId, ')
          ..write('topicId: $topicId, ')
          ..write('conceptId: $conceptId, ')
          ..write('type: $type, ')
          ..write('difficulty: $difficulty, ')
          ..write('stemJson: $stemJson, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('answerJson: $answerJson, ')
          ..write('solutionJson: $solutionJson, ')
          ..write('explanation: $explanation, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('source: $source, ')
          ..write('isParametric: $isParametric, ')
          ..write('templateId: $templateId, ')
          ..write('parentId: $parentId, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('canonicalHash: $canonicalHash, ')
          ..write('randomKey: $randomKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionAttemptsTable extends QuestionAttempts
    with TableInfo<$QuestionAttemptsTable, QuestionAttemptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionAttemptsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conceptIdMeta = const VerificationMeta(
    'conceptId',
  );
  @override
  late final GeneratedColumn<String> conceptId = GeneratedColumn<String>(
    'concept_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userAnswerJsonMeta = const VerificationMeta(
    'userAnswerJson',
  );
  @override
  late final GeneratedColumn<String> userAnswerJson = GeneratedColumn<String>(
    'user_answer_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _partialCreditMeta = const VerificationMeta(
    'partialCredit',
  );
  @override
  late final GeneratedColumn<bool> partialCredit = GeneratedColumn<bool>(
    'partial_credit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("partial_credit" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _timeSpentMsMeta = const VerificationMeta(
    'timeSpentMs',
  );
  @override
  late final GeneratedColumn<int> timeSpentMs = GeneratedColumn<int>(
    'time_spent_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('practice'),
  );
  static const VerificationMeta _examMeta = const VerificationMeta('exam');
  @override
  late final GeneratedColumn<String> exam = GeneratedColumn<String>(
    'exam',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorTagMeta = const VerificationMeta(
    'errorTag',
  );
  @override
  late final GeneratedColumn<String> errorTag = GeneratedColumn<String>(
    'error_tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    questionId,
    subject,
    chapterId,
    topicId,
    conceptId,
    type,
    difficulty,
    userAnswerJson,
    correct,
    score,
    partialCredit,
    timeSpentMs,
    mode,
    exam,
    errorTag,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionAttemptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    }
    if (data.containsKey('concept_id')) {
      context.handle(
        _conceptIdMeta,
        conceptId.isAcceptableOrUnknown(data['concept_id']!, _conceptIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('user_answer_json')) {
      context.handle(
        _userAnswerJsonMeta,
        userAnswerJson.isAcceptableOrUnknown(
          data['user_answer_json']!,
          _userAnswerJsonMeta,
        ),
      );
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('partial_credit')) {
      context.handle(
        _partialCreditMeta,
        partialCredit.isAcceptableOrUnknown(
          data['partial_credit']!,
          _partialCreditMeta,
        ),
      );
    }
    if (data.containsKey('time_spent_ms')) {
      context.handle(
        _timeSpentMsMeta,
        timeSpentMs.isAcceptableOrUnknown(
          data['time_spent_ms']!,
          _timeSpentMsMeta,
        ),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('exam')) {
      context.handle(
        _examMeta,
        exam.isAcceptableOrUnknown(data['exam']!, _examMeta),
      );
    }
    if (data.containsKey('error_tag')) {
      context.handle(
        _errorTagMeta,
        errorTag.isAcceptableOrUnknown(data['error_tag']!, _errorTagMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionAttemptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionAttemptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      ),
      conceptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}concept_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty'],
      )!,
      userAnswerJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_answer_json'],
      ),
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      partialCredit: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}partial_credit'],
      )!,
      timeSpentMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_spent_ms'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      exam: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam'],
      ),
      errorTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_tag'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QuestionAttemptsTable createAlias(String alias) {
    return $QuestionAttemptsTable(attachedDatabase, alias);
  }
}

class QuestionAttemptRow extends DataClass
    implements Insertable<QuestionAttemptRow> {
  final int id;
  final String? sessionId;
  final String questionId;
  final String subject;
  final String chapterId;
  final String? topicId;
  final String? conceptId;
  final String type;
  final int difficulty;
  final String? userAnswerJson;
  final bool correct;

  /// 0.0..1.0 credit from the grader (R3-18): keeps partial credit for
  /// multi-key/matrix answers instead of collapsing to a bool.
  final double score;
  final bool partialCredit;
  final int timeSpentMs;
  final String mode;
  final String? exam;
  final String? errorTag;
  final DateTime createdAt;
  const QuestionAttemptRow({
    required this.id,
    this.sessionId,
    required this.questionId,
    required this.subject,
    required this.chapterId,
    this.topicId,
    this.conceptId,
    required this.type,
    required this.difficulty,
    this.userAnswerJson,
    required this.correct,
    required this.score,
    required this.partialCredit,
    required this.timeSpentMs,
    required this.mode,
    this.exam,
    this.errorTag,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['question_id'] = Variable<String>(questionId);
    map['subject'] = Variable<String>(subject);
    map['chapter_id'] = Variable<String>(chapterId);
    if (!nullToAbsent || topicId != null) {
      map['topic_id'] = Variable<String>(topicId);
    }
    if (!nullToAbsent || conceptId != null) {
      map['concept_id'] = Variable<String>(conceptId);
    }
    map['type'] = Variable<String>(type);
    map['difficulty'] = Variable<int>(difficulty);
    if (!nullToAbsent || userAnswerJson != null) {
      map['user_answer_json'] = Variable<String>(userAnswerJson);
    }
    map['correct'] = Variable<bool>(correct);
    map['score'] = Variable<double>(score);
    map['partial_credit'] = Variable<bool>(partialCredit);
    map['time_spent_ms'] = Variable<int>(timeSpentMs);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || exam != null) {
      map['exam'] = Variable<String>(exam);
    }
    if (!nullToAbsent || errorTag != null) {
      map['error_tag'] = Variable<String>(errorTag);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  QuestionAttemptsCompanion toCompanion(bool nullToAbsent) {
    return QuestionAttemptsCompanion(
      id: Value(id),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      questionId: Value(questionId),
      subject: Value(subject),
      chapterId: Value(chapterId),
      topicId: topicId == null && nullToAbsent
          ? const Value.absent()
          : Value(topicId),
      conceptId: conceptId == null && nullToAbsent
          ? const Value.absent()
          : Value(conceptId),
      type: Value(type),
      difficulty: Value(difficulty),
      userAnswerJson: userAnswerJson == null && nullToAbsent
          ? const Value.absent()
          : Value(userAnswerJson),
      correct: Value(correct),
      score: Value(score),
      partialCredit: Value(partialCredit),
      timeSpentMs: Value(timeSpentMs),
      mode: Value(mode),
      exam: exam == null && nullToAbsent ? const Value.absent() : Value(exam),
      errorTag: errorTag == null && nullToAbsent
          ? const Value.absent()
          : Value(errorTag),
      createdAt: Value(createdAt),
    );
  }

  factory QuestionAttemptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionAttemptRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      subject: serializer.fromJson<String>(json['subject']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      topicId: serializer.fromJson<String?>(json['topicId']),
      conceptId: serializer.fromJson<String?>(json['conceptId']),
      type: serializer.fromJson<String>(json['type']),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      userAnswerJson: serializer.fromJson<String?>(json['userAnswerJson']),
      correct: serializer.fromJson<bool>(json['correct']),
      score: serializer.fromJson<double>(json['score']),
      partialCredit: serializer.fromJson<bool>(json['partialCredit']),
      timeSpentMs: serializer.fromJson<int>(json['timeSpentMs']),
      mode: serializer.fromJson<String>(json['mode']),
      exam: serializer.fromJson<String?>(json['exam']),
      errorTag: serializer.fromJson<String?>(json['errorTag']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String?>(sessionId),
      'questionId': serializer.toJson<String>(questionId),
      'subject': serializer.toJson<String>(subject),
      'chapterId': serializer.toJson<String>(chapterId),
      'topicId': serializer.toJson<String?>(topicId),
      'conceptId': serializer.toJson<String?>(conceptId),
      'type': serializer.toJson<String>(type),
      'difficulty': serializer.toJson<int>(difficulty),
      'userAnswerJson': serializer.toJson<String?>(userAnswerJson),
      'correct': serializer.toJson<bool>(correct),
      'score': serializer.toJson<double>(score),
      'partialCredit': serializer.toJson<bool>(partialCredit),
      'timeSpentMs': serializer.toJson<int>(timeSpentMs),
      'mode': serializer.toJson<String>(mode),
      'exam': serializer.toJson<String?>(exam),
      'errorTag': serializer.toJson<String?>(errorTag),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  QuestionAttemptRow copyWith({
    int? id,
    Value<String?> sessionId = const Value.absent(),
    String? questionId,
    String? subject,
    String? chapterId,
    Value<String?> topicId = const Value.absent(),
    Value<String?> conceptId = const Value.absent(),
    String? type,
    int? difficulty,
    Value<String?> userAnswerJson = const Value.absent(),
    bool? correct,
    double? score,
    bool? partialCredit,
    int? timeSpentMs,
    String? mode,
    Value<String?> exam = const Value.absent(),
    Value<String?> errorTag = const Value.absent(),
    DateTime? createdAt,
  }) => QuestionAttemptRow(
    id: id ?? this.id,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    questionId: questionId ?? this.questionId,
    subject: subject ?? this.subject,
    chapterId: chapterId ?? this.chapterId,
    topicId: topicId.present ? topicId.value : this.topicId,
    conceptId: conceptId.present ? conceptId.value : this.conceptId,
    type: type ?? this.type,
    difficulty: difficulty ?? this.difficulty,
    userAnswerJson: userAnswerJson.present
        ? userAnswerJson.value
        : this.userAnswerJson,
    correct: correct ?? this.correct,
    score: score ?? this.score,
    partialCredit: partialCredit ?? this.partialCredit,
    timeSpentMs: timeSpentMs ?? this.timeSpentMs,
    mode: mode ?? this.mode,
    exam: exam.present ? exam.value : this.exam,
    errorTag: errorTag.present ? errorTag.value : this.errorTag,
    createdAt: createdAt ?? this.createdAt,
  );
  QuestionAttemptRow copyWithCompanion(QuestionAttemptsCompanion data) {
    return QuestionAttemptRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      subject: data.subject.present ? data.subject.value : this.subject,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      conceptId: data.conceptId.present ? data.conceptId.value : this.conceptId,
      type: data.type.present ? data.type.value : this.type,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      userAnswerJson: data.userAnswerJson.present
          ? data.userAnswerJson.value
          : this.userAnswerJson,
      correct: data.correct.present ? data.correct.value : this.correct,
      score: data.score.present ? data.score.value : this.score,
      partialCredit: data.partialCredit.present
          ? data.partialCredit.value
          : this.partialCredit,
      timeSpentMs: data.timeSpentMs.present
          ? data.timeSpentMs.value
          : this.timeSpentMs,
      mode: data.mode.present ? data.mode.value : this.mode,
      exam: data.exam.present ? data.exam.value : this.exam,
      errorTag: data.errorTag.present ? data.errorTag.value : this.errorTag,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionAttemptRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('questionId: $questionId, ')
          ..write('subject: $subject, ')
          ..write('chapterId: $chapterId, ')
          ..write('topicId: $topicId, ')
          ..write('conceptId: $conceptId, ')
          ..write('type: $type, ')
          ..write('difficulty: $difficulty, ')
          ..write('userAnswerJson: $userAnswerJson, ')
          ..write('correct: $correct, ')
          ..write('score: $score, ')
          ..write('partialCredit: $partialCredit, ')
          ..write('timeSpentMs: $timeSpentMs, ')
          ..write('mode: $mode, ')
          ..write('exam: $exam, ')
          ..write('errorTag: $errorTag, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    questionId,
    subject,
    chapterId,
    topicId,
    conceptId,
    type,
    difficulty,
    userAnswerJson,
    correct,
    score,
    partialCredit,
    timeSpentMs,
    mode,
    exam,
    errorTag,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionAttemptRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.questionId == this.questionId &&
          other.subject == this.subject &&
          other.chapterId == this.chapterId &&
          other.topicId == this.topicId &&
          other.conceptId == this.conceptId &&
          other.type == this.type &&
          other.difficulty == this.difficulty &&
          other.userAnswerJson == this.userAnswerJson &&
          other.correct == this.correct &&
          other.score == this.score &&
          other.partialCredit == this.partialCredit &&
          other.timeSpentMs == this.timeSpentMs &&
          other.mode == this.mode &&
          other.exam == this.exam &&
          other.errorTag == this.errorTag &&
          other.createdAt == this.createdAt);
}

class QuestionAttemptsCompanion extends UpdateCompanion<QuestionAttemptRow> {
  final Value<int> id;
  final Value<String?> sessionId;
  final Value<String> questionId;
  final Value<String> subject;
  final Value<String> chapterId;
  final Value<String?> topicId;
  final Value<String?> conceptId;
  final Value<String> type;
  final Value<int> difficulty;
  final Value<String?> userAnswerJson;
  final Value<bool> correct;
  final Value<double> score;
  final Value<bool> partialCredit;
  final Value<int> timeSpentMs;
  final Value<String> mode;
  final Value<String?> exam;
  final Value<String?> errorTag;
  final Value<DateTime> createdAt;
  const QuestionAttemptsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.subject = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.topicId = const Value.absent(),
    this.conceptId = const Value.absent(),
    this.type = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.userAnswerJson = const Value.absent(),
    this.correct = const Value.absent(),
    this.score = const Value.absent(),
    this.partialCredit = const Value.absent(),
    this.timeSpentMs = const Value.absent(),
    this.mode = const Value.absent(),
    this.exam = const Value.absent(),
    this.errorTag = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  QuestionAttemptsCompanion.insert({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    required String questionId,
    required String subject,
    required String chapterId,
    this.topicId = const Value.absent(),
    this.conceptId = const Value.absent(),
    required String type,
    required int difficulty,
    this.userAnswerJson = const Value.absent(),
    required bool correct,
    this.score = const Value.absent(),
    this.partialCredit = const Value.absent(),
    this.timeSpentMs = const Value.absent(),
    this.mode = const Value.absent(),
    this.exam = const Value.absent(),
    this.errorTag = const Value.absent(),
    required DateTime createdAt,
  }) : questionId = Value(questionId),
       subject = Value(subject),
       chapterId = Value(chapterId),
       type = Value(type),
       difficulty = Value(difficulty),
       correct = Value(correct),
       createdAt = Value(createdAt);
  static Insertable<QuestionAttemptRow> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<String>? questionId,
    Expression<String>? subject,
    Expression<String>? chapterId,
    Expression<String>? topicId,
    Expression<String>? conceptId,
    Expression<String>? type,
    Expression<int>? difficulty,
    Expression<String>? userAnswerJson,
    Expression<bool>? correct,
    Expression<double>? score,
    Expression<bool>? partialCredit,
    Expression<int>? timeSpentMs,
    Expression<String>? mode,
    Expression<String>? exam,
    Expression<String>? errorTag,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (questionId != null) 'question_id': questionId,
      if (subject != null) 'subject': subject,
      if (chapterId != null) 'chapter_id': chapterId,
      if (topicId != null) 'topic_id': topicId,
      if (conceptId != null) 'concept_id': conceptId,
      if (type != null) 'type': type,
      if (difficulty != null) 'difficulty': difficulty,
      if (userAnswerJson != null) 'user_answer_json': userAnswerJson,
      if (correct != null) 'correct': correct,
      if (score != null) 'score': score,
      if (partialCredit != null) 'partial_credit': partialCredit,
      if (timeSpentMs != null) 'time_spent_ms': timeSpentMs,
      if (mode != null) 'mode': mode,
      if (exam != null) 'exam': exam,
      if (errorTag != null) 'error_tag': errorTag,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  QuestionAttemptsCompanion copyWith({
    Value<int>? id,
    Value<String?>? sessionId,
    Value<String>? questionId,
    Value<String>? subject,
    Value<String>? chapterId,
    Value<String?>? topicId,
    Value<String?>? conceptId,
    Value<String>? type,
    Value<int>? difficulty,
    Value<String?>? userAnswerJson,
    Value<bool>? correct,
    Value<double>? score,
    Value<bool>? partialCredit,
    Value<int>? timeSpentMs,
    Value<String>? mode,
    Value<String?>? exam,
    Value<String?>? errorTag,
    Value<DateTime>? createdAt,
  }) {
    return QuestionAttemptsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      questionId: questionId ?? this.questionId,
      subject: subject ?? this.subject,
      chapterId: chapterId ?? this.chapterId,
      topicId: topicId ?? this.topicId,
      conceptId: conceptId ?? this.conceptId,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      userAnswerJson: userAnswerJson ?? this.userAnswerJson,
      correct: correct ?? this.correct,
      score: score ?? this.score,
      partialCredit: partialCredit ?? this.partialCredit,
      timeSpentMs: timeSpentMs ?? this.timeSpentMs,
      mode: mode ?? this.mode,
      exam: exam ?? this.exam,
      errorTag: errorTag ?? this.errorTag,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (conceptId.present) {
      map['concept_id'] = Variable<String>(conceptId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (userAnswerJson.present) {
      map['user_answer_json'] = Variable<String>(userAnswerJson.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (partialCredit.present) {
      map['partial_credit'] = Variable<bool>(partialCredit.value);
    }
    if (timeSpentMs.present) {
      map['time_spent_ms'] = Variable<int>(timeSpentMs.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (exam.present) {
      map['exam'] = Variable<String>(exam.value);
    }
    if (errorTag.present) {
      map['error_tag'] = Variable<String>(errorTag.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('questionId: $questionId, ')
          ..write('subject: $subject, ')
          ..write('chapterId: $chapterId, ')
          ..write('topicId: $topicId, ')
          ..write('conceptId: $conceptId, ')
          ..write('type: $type, ')
          ..write('difficulty: $difficulty, ')
          ..write('userAnswerJson: $userAnswerJson, ')
          ..write('correct: $correct, ')
          ..write('score: $score, ')
          ..write('partialCredit: $partialCredit, ')
          ..write('timeSpentMs: $timeSpentMs, ')
          ..write('mode: $mode, ')
          ..write('exam: $exam, ')
          ..write('errorTag: $errorTag, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TestSessionsTable extends TestSessions
    with TableInfo<$TestSessionsTable, TestSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TestSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examMeta = const VerificationMeta('exam');
  @override
  late final GeneratedColumn<String> exam = GeneratedColumn<String>(
    'exam',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patternIdMeta = const VerificationMeta(
    'patternId',
  );
  @override
  late final GeneratedColumn<String> patternId = GeneratedColumn<String>(
    'pattern_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _questionIdsJsonMeta = const VerificationMeta(
    'questionIdsJson',
  );
  @override
  late final GeneratedColumn<String> questionIdsJson = GeneratedColumn<String>(
    'question_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('created'),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _submittedAtMeta = const VerificationMeta(
    'submittedAt',
  );
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
    'submitted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreRawMeta = const VerificationMeta(
    'scoreRaw',
  );
  @override
  late final GeneratedColumn<double> scoreRaw = GeneratedColumn<double>(
    'score_raw',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreMaxMeta = const VerificationMeta(
    'scoreMax',
  );
  @override
  late final GeneratedColumn<double> scoreMax = GeneratedColumn<double>(
    'score_max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mode,
    exam,
    patternId,
    configJson,
    questionIdsJson,
    state,
    createdAt,
    startedAt,
    submittedAt,
    scoreRaw,
    scoreMax,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'test_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TestSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('exam')) {
      context.handle(
        _examMeta,
        exam.isAcceptableOrUnknown(data['exam']!, _examMeta),
      );
    } else if (isInserting) {
      context.missing(_examMeta);
    }
    if (data.containsKey('pattern_id')) {
      context.handle(
        _patternIdMeta,
        patternId.isAcceptableOrUnknown(data['pattern_id']!, _patternIdMeta),
      );
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    }
    if (data.containsKey('question_ids_json')) {
      context.handle(
        _questionIdsJsonMeta,
        questionIdsJson.isAcceptableOrUnknown(
          data['question_ids_json']!,
          _questionIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
        _submittedAtMeta,
        submittedAt.isAcceptableOrUnknown(
          data['submitted_at']!,
          _submittedAtMeta,
        ),
      );
    }
    if (data.containsKey('score_raw')) {
      context.handle(
        _scoreRawMeta,
        scoreRaw.isAcceptableOrUnknown(data['score_raw']!, _scoreRawMeta),
      );
    }
    if (data.containsKey('score_max')) {
      context.handle(
        _scoreMaxMeta,
        scoreMax.isAcceptableOrUnknown(data['score_max']!, _scoreMaxMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TestSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TestSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      exam: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam'],
      )!,
      patternId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern_id'],
      ),
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      questionIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_ids_json'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      submittedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}submitted_at'],
      ),
      scoreRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score_raw'],
      ),
      scoreMax: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score_max'],
      ),
    );
  }

  @override
  $TestSessionsTable createAlias(String alias) {
    return $TestSessionsTable(attachedDatabase, alias);
  }
}

class TestSessionRow extends DataClass implements Insertable<TestSessionRow> {
  final String id;
  final String mode;
  final String exam;
  final String? patternId;
  final String configJson;
  final String questionIdsJson;
  final String state;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? submittedAt;
  final double? scoreRaw;
  final double? scoreMax;
  const TestSessionRow({
    required this.id,
    required this.mode,
    required this.exam,
    this.patternId,
    required this.configJson,
    required this.questionIdsJson,
    required this.state,
    required this.createdAt,
    this.startedAt,
    this.submittedAt,
    this.scoreRaw,
    this.scoreMax,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mode'] = Variable<String>(mode);
    map['exam'] = Variable<String>(exam);
    if (!nullToAbsent || patternId != null) {
      map['pattern_id'] = Variable<String>(patternId);
    }
    map['config_json'] = Variable<String>(configJson);
    map['question_ids_json'] = Variable<String>(questionIdsJson);
    map['state'] = Variable<String>(state);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || submittedAt != null) {
      map['submitted_at'] = Variable<DateTime>(submittedAt);
    }
    if (!nullToAbsent || scoreRaw != null) {
      map['score_raw'] = Variable<double>(scoreRaw);
    }
    if (!nullToAbsent || scoreMax != null) {
      map['score_max'] = Variable<double>(scoreMax);
    }
    return map;
  }

  TestSessionsCompanion toCompanion(bool nullToAbsent) {
    return TestSessionsCompanion(
      id: Value(id),
      mode: Value(mode),
      exam: Value(exam),
      patternId: patternId == null && nullToAbsent
          ? const Value.absent()
          : Value(patternId),
      configJson: Value(configJson),
      questionIdsJson: Value(questionIdsJson),
      state: Value(state),
      createdAt: Value(createdAt),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      submittedAt: submittedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(submittedAt),
      scoreRaw: scoreRaw == null && nullToAbsent
          ? const Value.absent()
          : Value(scoreRaw),
      scoreMax: scoreMax == null && nullToAbsent
          ? const Value.absent()
          : Value(scoreMax),
    );
  }

  factory TestSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TestSessionRow(
      id: serializer.fromJson<String>(json['id']),
      mode: serializer.fromJson<String>(json['mode']),
      exam: serializer.fromJson<String>(json['exam']),
      patternId: serializer.fromJson<String?>(json['patternId']),
      configJson: serializer.fromJson<String>(json['configJson']),
      questionIdsJson: serializer.fromJson<String>(json['questionIdsJson']),
      state: serializer.fromJson<String>(json['state']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      submittedAt: serializer.fromJson<DateTime?>(json['submittedAt']),
      scoreRaw: serializer.fromJson<double?>(json['scoreRaw']),
      scoreMax: serializer.fromJson<double?>(json['scoreMax']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mode': serializer.toJson<String>(mode),
      'exam': serializer.toJson<String>(exam),
      'patternId': serializer.toJson<String?>(patternId),
      'configJson': serializer.toJson<String>(configJson),
      'questionIdsJson': serializer.toJson<String>(questionIdsJson),
      'state': serializer.toJson<String>(state),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'submittedAt': serializer.toJson<DateTime?>(submittedAt),
      'scoreRaw': serializer.toJson<double?>(scoreRaw),
      'scoreMax': serializer.toJson<double?>(scoreMax),
    };
  }

  TestSessionRow copyWith({
    String? id,
    String? mode,
    String? exam,
    Value<String?> patternId = const Value.absent(),
    String? configJson,
    String? questionIdsJson,
    String? state,
    DateTime? createdAt,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> submittedAt = const Value.absent(),
    Value<double?> scoreRaw = const Value.absent(),
    Value<double?> scoreMax = const Value.absent(),
  }) => TestSessionRow(
    id: id ?? this.id,
    mode: mode ?? this.mode,
    exam: exam ?? this.exam,
    patternId: patternId.present ? patternId.value : this.patternId,
    configJson: configJson ?? this.configJson,
    questionIdsJson: questionIdsJson ?? this.questionIdsJson,
    state: state ?? this.state,
    createdAt: createdAt ?? this.createdAt,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    submittedAt: submittedAt.present ? submittedAt.value : this.submittedAt,
    scoreRaw: scoreRaw.present ? scoreRaw.value : this.scoreRaw,
    scoreMax: scoreMax.present ? scoreMax.value : this.scoreMax,
  );
  TestSessionRow copyWithCompanion(TestSessionsCompanion data) {
    return TestSessionRow(
      id: data.id.present ? data.id.value : this.id,
      mode: data.mode.present ? data.mode.value : this.mode,
      exam: data.exam.present ? data.exam.value : this.exam,
      patternId: data.patternId.present ? data.patternId.value : this.patternId,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      questionIdsJson: data.questionIdsJson.present
          ? data.questionIdsJson.value
          : this.questionIdsJson,
      state: data.state.present ? data.state.value : this.state,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      submittedAt: data.submittedAt.present
          ? data.submittedAt.value
          : this.submittedAt,
      scoreRaw: data.scoreRaw.present ? data.scoreRaw.value : this.scoreRaw,
      scoreMax: data.scoreMax.present ? data.scoreMax.value : this.scoreMax,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TestSessionRow(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('exam: $exam, ')
          ..write('patternId: $patternId, ')
          ..write('configJson: $configJson, ')
          ..write('questionIdsJson: $questionIdsJson, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('scoreRaw: $scoreRaw, ')
          ..write('scoreMax: $scoreMax')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mode,
    exam,
    patternId,
    configJson,
    questionIdsJson,
    state,
    createdAt,
    startedAt,
    submittedAt,
    scoreRaw,
    scoreMax,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TestSessionRow &&
          other.id == this.id &&
          other.mode == this.mode &&
          other.exam == this.exam &&
          other.patternId == this.patternId &&
          other.configJson == this.configJson &&
          other.questionIdsJson == this.questionIdsJson &&
          other.state == this.state &&
          other.createdAt == this.createdAt &&
          other.startedAt == this.startedAt &&
          other.submittedAt == this.submittedAt &&
          other.scoreRaw == this.scoreRaw &&
          other.scoreMax == this.scoreMax);
}

class TestSessionsCompanion extends UpdateCompanion<TestSessionRow> {
  final Value<String> id;
  final Value<String> mode;
  final Value<String> exam;
  final Value<String?> patternId;
  final Value<String> configJson;
  final Value<String> questionIdsJson;
  final Value<String> state;
  final Value<DateTime> createdAt;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> submittedAt;
  final Value<double?> scoreRaw;
  final Value<double?> scoreMax;
  final Value<int> rowid;
  const TestSessionsCompanion({
    this.id = const Value.absent(),
    this.mode = const Value.absent(),
    this.exam = const Value.absent(),
    this.patternId = const Value.absent(),
    this.configJson = const Value.absent(),
    this.questionIdsJson = const Value.absent(),
    this.state = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.scoreRaw = const Value.absent(),
    this.scoreMax = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TestSessionsCompanion.insert({
    required String id,
    required String mode,
    required String exam,
    this.patternId = const Value.absent(),
    this.configJson = const Value.absent(),
    this.questionIdsJson = const Value.absent(),
    this.state = const Value.absent(),
    required DateTime createdAt,
    this.startedAt = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.scoreRaw = const Value.absent(),
    this.scoreMax = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mode = Value(mode),
       exam = Value(exam),
       createdAt = Value(createdAt);
  static Insertable<TestSessionRow> custom({
    Expression<String>? id,
    Expression<String>? mode,
    Expression<String>? exam,
    Expression<String>? patternId,
    Expression<String>? configJson,
    Expression<String>? questionIdsJson,
    Expression<String>? state,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? submittedAt,
    Expression<double>? scoreRaw,
    Expression<double>? scoreMax,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mode != null) 'mode': mode,
      if (exam != null) 'exam': exam,
      if (patternId != null) 'pattern_id': patternId,
      if (configJson != null) 'config_json': configJson,
      if (questionIdsJson != null) 'question_ids_json': questionIdsJson,
      if (state != null) 'state': state,
      if (createdAt != null) 'created_at': createdAt,
      if (startedAt != null) 'started_at': startedAt,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (scoreRaw != null) 'score_raw': scoreRaw,
      if (scoreMax != null) 'score_max': scoreMax,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TestSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? mode,
    Value<String>? exam,
    Value<String?>? patternId,
    Value<String>? configJson,
    Value<String>? questionIdsJson,
    Value<String>? state,
    Value<DateTime>? createdAt,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? submittedAt,
    Value<double?>? scoreRaw,
    Value<double?>? scoreMax,
    Value<int>? rowid,
  }) {
    return TestSessionsCompanion(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      exam: exam ?? this.exam,
      patternId: patternId ?? this.patternId,
      configJson: configJson ?? this.configJson,
      questionIdsJson: questionIdsJson ?? this.questionIdsJson,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      submittedAt: submittedAt ?? this.submittedAt,
      scoreRaw: scoreRaw ?? this.scoreRaw,
      scoreMax: scoreMax ?? this.scoreMax,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (exam.present) {
      map['exam'] = Variable<String>(exam.value);
    }
    if (patternId.present) {
      map['pattern_id'] = Variable<String>(patternId.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (questionIdsJson.present) {
      map['question_ids_json'] = Variable<String>(questionIdsJson.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    if (scoreRaw.present) {
      map['score_raw'] = Variable<double>(scoreRaw.value);
    }
    if (scoreMax.present) {
      map['score_max'] = Variable<double>(scoreMax.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TestSessionsCompanion(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('exam: $exam, ')
          ..write('patternId: $patternId, ')
          ..write('configJson: $configJson, ')
          ..write('questionIdsJson: $questionIdsJson, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('scoreRaw: $scoreRaw, ')
          ..write('scoreMax: $scoreMax, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TopicStatsTable extends TopicStats
    with TableInfo<$TopicStatsTable, TopicStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TopicStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _masteryMeta = const VerificationMeta(
    'mastery',
  );
  @override
  late final GeneratedColumn<double> mastery = GeneratedColumn<double>(
    'mastery',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _attemptsCountMeta = const VerificationMeta(
    'attemptsCount',
  );
  @override
  late final GeneratedColumn<int> attemptsCount = GeneratedColumn<int>(
    'attempts_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _streakCorrectMeta = const VerificationMeta(
    'streakCorrect',
  );
  @override
  late final GeneratedColumn<int> streakCorrect = GeneratedColumn<int>(
    'streak_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _streakWrongMeta = const VerificationMeta(
    'streakWrong',
  );
  @override
  late final GeneratedColumn<int> streakWrong = GeneratedColumn<int>(
    'streak_wrong',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avgTimeMsMeta = const VerificationMeta(
    'avgTimeMs',
  );
  @override
  late final GeneratedColumn<int> avgTimeMs = GeneratedColumn<int>(
    'avg_time_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCorrectAtMeta = const VerificationMeta(
    'lastCorrectAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastCorrectAt =
      GeneratedColumn<DateTime>(
        'last_correct_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _scoreCacheMeta = const VerificationMeta(
    'scoreCache',
  );
  @override
  late final GeneratedColumn<double> scoreCache = GeneratedColumn<double>(
    'score_cache',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    topicId,
    mastery,
    confidence,
    attemptsCount,
    correctCount,
    streakCorrect,
    streakWrong,
    avgTimeMs,
    lastSeenAt,
    lastCorrectAt,
    scoreCache,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topic_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<TopicStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('mastery')) {
      context.handle(
        _masteryMeta,
        mastery.isAcceptableOrUnknown(data['mastery']!, _masteryMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('attempts_count')) {
      context.handle(
        _attemptsCountMeta,
        attemptsCount.isAcceptableOrUnknown(
          data['attempts_count']!,
          _attemptsCountMeta,
        ),
      );
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    }
    if (data.containsKey('streak_correct')) {
      context.handle(
        _streakCorrectMeta,
        streakCorrect.isAcceptableOrUnknown(
          data['streak_correct']!,
          _streakCorrectMeta,
        ),
      );
    }
    if (data.containsKey('streak_wrong')) {
      context.handle(
        _streakWrongMeta,
        streakWrong.isAcceptableOrUnknown(
          data['streak_wrong']!,
          _streakWrongMeta,
        ),
      );
    }
    if (data.containsKey('avg_time_ms')) {
      context.handle(
        _avgTimeMsMeta,
        avgTimeMs.isAcceptableOrUnknown(data['avg_time_ms']!, _avgTimeMsMeta),
      );
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    }
    if (data.containsKey('last_correct_at')) {
      context.handle(
        _lastCorrectAtMeta,
        lastCorrectAt.isAcceptableOrUnknown(
          data['last_correct_at']!,
          _lastCorrectAtMeta,
        ),
      );
    }
    if (data.containsKey('score_cache')) {
      context.handle(
        _scoreCacheMeta,
        scoreCache.isAcceptableOrUnknown(data['score_cache']!, _scoreCacheMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {topicId};
  @override
  TopicStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TopicStatRow(
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      mastery: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mastery'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      attemptsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts_count'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      streakCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_correct'],
      )!,
      streakWrong: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_wrong'],
      )!,
      avgTimeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avg_time_ms'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      ),
      lastCorrectAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_correct_at'],
      ),
      scoreCache: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score_cache'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TopicStatsTable createAlias(String alias) {
    return $TopicStatsTable(attachedDatabase, alias);
  }
}

class TopicStatRow extends DataClass implements Insertable<TopicStatRow> {
  final String topicId;
  final double mastery;
  final double confidence;
  final int attemptsCount;
  final int correctCount;
  final int streakCorrect;
  final int streakWrong;
  final int avgTimeMs;
  final DateTime? lastSeenAt;
  final DateTime? lastCorrectAt;
  final double scoreCache;
  final DateTime updatedAt;
  const TopicStatRow({
    required this.topicId,
    required this.mastery,
    required this.confidence,
    required this.attemptsCount,
    required this.correctCount,
    required this.streakCorrect,
    required this.streakWrong,
    required this.avgTimeMs,
    this.lastSeenAt,
    this.lastCorrectAt,
    required this.scoreCache,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['topic_id'] = Variable<String>(topicId);
    map['mastery'] = Variable<double>(mastery);
    map['confidence'] = Variable<double>(confidence);
    map['attempts_count'] = Variable<int>(attemptsCount);
    map['correct_count'] = Variable<int>(correctCount);
    map['streak_correct'] = Variable<int>(streakCorrect);
    map['streak_wrong'] = Variable<int>(streakWrong);
    map['avg_time_ms'] = Variable<int>(avgTimeMs);
    if (!nullToAbsent || lastSeenAt != null) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    }
    if (!nullToAbsent || lastCorrectAt != null) {
      map['last_correct_at'] = Variable<DateTime>(lastCorrectAt);
    }
    map['score_cache'] = Variable<double>(scoreCache);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TopicStatsCompanion toCompanion(bool nullToAbsent) {
    return TopicStatsCompanion(
      topicId: Value(topicId),
      mastery: Value(mastery),
      confidence: Value(confidence),
      attemptsCount: Value(attemptsCount),
      correctCount: Value(correctCount),
      streakCorrect: Value(streakCorrect),
      streakWrong: Value(streakWrong),
      avgTimeMs: Value(avgTimeMs),
      lastSeenAt: lastSeenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeenAt),
      lastCorrectAt: lastCorrectAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCorrectAt),
      scoreCache: Value(scoreCache),
      updatedAt: Value(updatedAt),
    );
  }

  factory TopicStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TopicStatRow(
      topicId: serializer.fromJson<String>(json['topicId']),
      mastery: serializer.fromJson<double>(json['mastery']),
      confidence: serializer.fromJson<double>(json['confidence']),
      attemptsCount: serializer.fromJson<int>(json['attemptsCount']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      streakCorrect: serializer.fromJson<int>(json['streakCorrect']),
      streakWrong: serializer.fromJson<int>(json['streakWrong']),
      avgTimeMs: serializer.fromJson<int>(json['avgTimeMs']),
      lastSeenAt: serializer.fromJson<DateTime?>(json['lastSeenAt']),
      lastCorrectAt: serializer.fromJson<DateTime?>(json['lastCorrectAt']),
      scoreCache: serializer.fromJson<double>(json['scoreCache']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'topicId': serializer.toJson<String>(topicId),
      'mastery': serializer.toJson<double>(mastery),
      'confidence': serializer.toJson<double>(confidence),
      'attemptsCount': serializer.toJson<int>(attemptsCount),
      'correctCount': serializer.toJson<int>(correctCount),
      'streakCorrect': serializer.toJson<int>(streakCorrect),
      'streakWrong': serializer.toJson<int>(streakWrong),
      'avgTimeMs': serializer.toJson<int>(avgTimeMs),
      'lastSeenAt': serializer.toJson<DateTime?>(lastSeenAt),
      'lastCorrectAt': serializer.toJson<DateTime?>(lastCorrectAt),
      'scoreCache': serializer.toJson<double>(scoreCache),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TopicStatRow copyWith({
    String? topicId,
    double? mastery,
    double? confidence,
    int? attemptsCount,
    int? correctCount,
    int? streakCorrect,
    int? streakWrong,
    int? avgTimeMs,
    Value<DateTime?> lastSeenAt = const Value.absent(),
    Value<DateTime?> lastCorrectAt = const Value.absent(),
    double? scoreCache,
    DateTime? updatedAt,
  }) => TopicStatRow(
    topicId: topicId ?? this.topicId,
    mastery: mastery ?? this.mastery,
    confidence: confidence ?? this.confidence,
    attemptsCount: attemptsCount ?? this.attemptsCount,
    correctCount: correctCount ?? this.correctCount,
    streakCorrect: streakCorrect ?? this.streakCorrect,
    streakWrong: streakWrong ?? this.streakWrong,
    avgTimeMs: avgTimeMs ?? this.avgTimeMs,
    lastSeenAt: lastSeenAt.present ? lastSeenAt.value : this.lastSeenAt,
    lastCorrectAt: lastCorrectAt.present
        ? lastCorrectAt.value
        : this.lastCorrectAt,
    scoreCache: scoreCache ?? this.scoreCache,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TopicStatRow copyWithCompanion(TopicStatsCompanion data) {
    return TopicStatRow(
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      mastery: data.mastery.present ? data.mastery.value : this.mastery,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      attemptsCount: data.attemptsCount.present
          ? data.attemptsCount.value
          : this.attemptsCount,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      streakCorrect: data.streakCorrect.present
          ? data.streakCorrect.value
          : this.streakCorrect,
      streakWrong: data.streakWrong.present
          ? data.streakWrong.value
          : this.streakWrong,
      avgTimeMs: data.avgTimeMs.present ? data.avgTimeMs.value : this.avgTimeMs,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      lastCorrectAt: data.lastCorrectAt.present
          ? data.lastCorrectAt.value
          : this.lastCorrectAt,
      scoreCache: data.scoreCache.present
          ? data.scoreCache.value
          : this.scoreCache,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TopicStatRow(')
          ..write('topicId: $topicId, ')
          ..write('mastery: $mastery, ')
          ..write('confidence: $confidence, ')
          ..write('attemptsCount: $attemptsCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('streakCorrect: $streakCorrect, ')
          ..write('streakWrong: $streakWrong, ')
          ..write('avgTimeMs: $avgTimeMs, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('lastCorrectAt: $lastCorrectAt, ')
          ..write('scoreCache: $scoreCache, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    topicId,
    mastery,
    confidence,
    attemptsCount,
    correctCount,
    streakCorrect,
    streakWrong,
    avgTimeMs,
    lastSeenAt,
    lastCorrectAt,
    scoreCache,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TopicStatRow &&
          other.topicId == this.topicId &&
          other.mastery == this.mastery &&
          other.confidence == this.confidence &&
          other.attemptsCount == this.attemptsCount &&
          other.correctCount == this.correctCount &&
          other.streakCorrect == this.streakCorrect &&
          other.streakWrong == this.streakWrong &&
          other.avgTimeMs == this.avgTimeMs &&
          other.lastSeenAt == this.lastSeenAt &&
          other.lastCorrectAt == this.lastCorrectAt &&
          other.scoreCache == this.scoreCache &&
          other.updatedAt == this.updatedAt);
}

class TopicStatsCompanion extends UpdateCompanion<TopicStatRow> {
  final Value<String> topicId;
  final Value<double> mastery;
  final Value<double> confidence;
  final Value<int> attemptsCount;
  final Value<int> correctCount;
  final Value<int> streakCorrect;
  final Value<int> streakWrong;
  final Value<int> avgTimeMs;
  final Value<DateTime?> lastSeenAt;
  final Value<DateTime?> lastCorrectAt;
  final Value<double> scoreCache;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TopicStatsCompanion({
    this.topicId = const Value.absent(),
    this.mastery = const Value.absent(),
    this.confidence = const Value.absent(),
    this.attemptsCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.streakCorrect = const Value.absent(),
    this.streakWrong = const Value.absent(),
    this.avgTimeMs = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.lastCorrectAt = const Value.absent(),
    this.scoreCache = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TopicStatsCompanion.insert({
    required String topicId,
    this.mastery = const Value.absent(),
    this.confidence = const Value.absent(),
    this.attemptsCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.streakCorrect = const Value.absent(),
    this.streakWrong = const Value.absent(),
    this.avgTimeMs = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.lastCorrectAt = const Value.absent(),
    this.scoreCache = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : topicId = Value(topicId),
       updatedAt = Value(updatedAt);
  static Insertable<TopicStatRow> custom({
    Expression<String>? topicId,
    Expression<double>? mastery,
    Expression<double>? confidence,
    Expression<int>? attemptsCount,
    Expression<int>? correctCount,
    Expression<int>? streakCorrect,
    Expression<int>? streakWrong,
    Expression<int>? avgTimeMs,
    Expression<DateTime>? lastSeenAt,
    Expression<DateTime>? lastCorrectAt,
    Expression<double>? scoreCache,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (topicId != null) 'topic_id': topicId,
      if (mastery != null) 'mastery': mastery,
      if (confidence != null) 'confidence': confidence,
      if (attemptsCount != null) 'attempts_count': attemptsCount,
      if (correctCount != null) 'correct_count': correctCount,
      if (streakCorrect != null) 'streak_correct': streakCorrect,
      if (streakWrong != null) 'streak_wrong': streakWrong,
      if (avgTimeMs != null) 'avg_time_ms': avgTimeMs,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (lastCorrectAt != null) 'last_correct_at': lastCorrectAt,
      if (scoreCache != null) 'score_cache': scoreCache,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TopicStatsCompanion copyWith({
    Value<String>? topicId,
    Value<double>? mastery,
    Value<double>? confidence,
    Value<int>? attemptsCount,
    Value<int>? correctCount,
    Value<int>? streakCorrect,
    Value<int>? streakWrong,
    Value<int>? avgTimeMs,
    Value<DateTime?>? lastSeenAt,
    Value<DateTime?>? lastCorrectAt,
    Value<double>? scoreCache,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TopicStatsCompanion(
      topicId: topicId ?? this.topicId,
      mastery: mastery ?? this.mastery,
      confidence: confidence ?? this.confidence,
      attemptsCount: attemptsCount ?? this.attemptsCount,
      correctCount: correctCount ?? this.correctCount,
      streakCorrect: streakCorrect ?? this.streakCorrect,
      streakWrong: streakWrong ?? this.streakWrong,
      avgTimeMs: avgTimeMs ?? this.avgTimeMs,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      lastCorrectAt: lastCorrectAt ?? this.lastCorrectAt,
      scoreCache: scoreCache ?? this.scoreCache,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (mastery.present) {
      map['mastery'] = Variable<double>(mastery.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (attemptsCount.present) {
      map['attempts_count'] = Variable<int>(attemptsCount.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (streakCorrect.present) {
      map['streak_correct'] = Variable<int>(streakCorrect.value);
    }
    if (streakWrong.present) {
      map['streak_wrong'] = Variable<int>(streakWrong.value);
    }
    if (avgTimeMs.present) {
      map['avg_time_ms'] = Variable<int>(avgTimeMs.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    if (lastCorrectAt.present) {
      map['last_correct_at'] = Variable<DateTime>(lastCorrectAt.value);
    }
    if (scoreCache.present) {
      map['score_cache'] = Variable<double>(scoreCache.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicStatsCompanion(')
          ..write('topicId: $topicId, ')
          ..write('mastery: $mastery, ')
          ..write('confidence: $confidence, ')
          ..write('attemptsCount: $attemptsCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('streakCorrect: $streakCorrect, ')
          ..write('streakWrong: $streakWrong, ')
          ..write('avgTimeMs: $avgTimeMs, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('lastCorrectAt: $lastCorrectAt, ')
          ..write('scoreCache: $scoreCache, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $ReviewsTable reviews = $ReviewsTable(this);
  late final $ProgressTable progress = $ProgressTable(this);
  late final $AttemptsTable attempts = $AttemptsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $EntitlementTable entitlement = $EntitlementTable(this);
  late final $QuestionsTable questions = $QuestionsTable(this);
  late final $QuestionAttemptsTable questionAttempts = $QuestionAttemptsTable(
    this,
  );
  late final $TestSessionsTable testSessions = $TestSessionsTable(this);
  late final $TopicStatsTable topicStats = $TopicStatsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cards,
    reviews,
    progress,
    attempts,
    settings,
    entitlement,
    questions,
    questionAttempts,
    testSessions,
    topicStats,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reviews', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  Value<String?> syllabusItemId,
  required String front,
  required String back,
  required String cardType,
  Value<String?> cause,
  Value<int?> sourceAttemptId,
  Value<String?> imagePath,
  Value<String> tagsJson,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<DateTime?> dueAt,
  Value<String> phase,
  Value<int> step,
  Value<int> scheduledDays,
  Value<int> reps,
  Value<int> lapses,
  Value<DateTime?> lastReview,
  Value<String> algorithmVersion,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  Value<String?> syllabusItemId,
  Value<String> front,
  Value<String> back,
  Value<String> cardType,
  Value<String?> cause,
  Value<int?> sourceAttemptId,
  Value<String?> imagePath,
  Value<String> tagsJson,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<DateTime?> dueAt,
  Value<String> phase,
  Value<int> step,
  Value<int> scheduledDays,
  Value<int> reps,
  Value<int> lapses,
  Value<DateTime?> lastReview,
  Value<String> algorithmVersion,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, CardRow> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ReviewsTable, List<ReviewRow>> _reviewsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.reviews,
    aliasName: 'cards__id__reviews__card_id',
  );

  $$ReviewsTableProcessedTableManager get reviewsRefs {
    final manager = $$ReviewsTableTableManager(
      $_db,
      $_db.reviews,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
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

  ColumnFilters<String> get syllabusItemId => $composableBuilder(
    column: $table.syllabusItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get front => $composableBuilder(
    column: $table.front,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get back => $composableBuilder(
    column: $table.back,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardType => $composableBuilder(
    column: $table.cardType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cause => $composableBuilder(
    column: $table.cause,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceAttemptId => $composableBuilder(
    column: $table.sourceAttemptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> reviewsRefs(
    Expression<bool> Function($$ReviewsTableFilterComposer f) f,
  ) {
    final $$ReviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviews,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewsTableFilterComposer(
            $db: $db,
            $table: $db.reviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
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

  ColumnOrderings<String> get syllabusItemId => $composableBuilder(
    column: $table.syllabusItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get front => $composableBuilder(
    column: $table.front,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get back => $composableBuilder(
    column: $table.back,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardType => $composableBuilder(
    column: $table.cardType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cause => $composableBuilder(
    column: $table.cause,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceAttemptId => $composableBuilder(
    column: $table.sourceAttemptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syllabusItemId => $composableBuilder(
    column: $table.syllabusItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get front =>
      $composableBuilder(column: $table.front, builder: (column) => column);

  GeneratedColumn<String> get back =>
      $composableBuilder(column: $table.back, builder: (column) => column);

  GeneratedColumn<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => column);

  GeneratedColumn<String> get cause =>
      $composableBuilder(column: $table.cause, builder: (column) => column);

  GeneratedColumn<int> get sourceAttemptId => $composableBuilder(
    column: $table.sourceAttemptId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => column,
  );

  GeneratedColumn<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> reviewsRefs<T extends Object>(
    Expression<T> Function($$ReviewsTableAnnotationComposer a) f,
  ) {
    final $$ReviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviews,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          CardRow,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (CardRow, $$CardsTableReferences),
          CardRow,
          PrefetchHooks Function({bool reviewsRefs})
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syllabusItemId = const Value.absent(),
                Value<String> front = const Value.absent(),
                Value<String> back = const Value.absent(),
                Value<String> cardType = const Value.absent(),
                Value<String?> cause = const Value.absent(),
                Value<int?> sourceAttemptId = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReview = const Value.absent(),
                Value<String> algorithmVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                syllabusItemId: syllabusItemId,
                front: front,
                back: back,
                cardType: cardType,
                cause: cause,
                sourceAttemptId: sourceAttemptId,
                imagePath: imagePath,
                tagsJson: tagsJson,
                stability: stability,
                difficulty: difficulty,
                dueAt: dueAt,
                phase: phase,
                step: step,
                scheduledDays: scheduledDays,
                reps: reps,
                lapses: lapses,
                lastReview: lastReview,
                algorithmVersion: algorithmVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> syllabusItemId = const Value.absent(),
                required String front,
                required String back,
                required String cardType,
                Value<String?> cause = const Value.absent(),
                Value<int?> sourceAttemptId = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime?> lastReview = const Value.absent(),
                Value<String> algorithmVersion = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => CardsCompanion.insert(
                id: id,
                syllabusItemId: syllabusItemId,
                front: front,
                back: back,
                cardType: cardType,
                cause: cause,
                sourceAttemptId: sourceAttemptId,
                imagePath: imagePath,
                tagsJson: tagsJson,
                stability: stability,
                difficulty: difficulty,
                dueAt: dueAt,
                phase: phase,
                step: step,
                scheduledDays: scheduledDays,
                reps: reps,
                lapses: lapses,
                lastReview: lastReview,
                algorithmVersion: algorithmVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, CardRow>(table),
                  $$CardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({reviewsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (reviewsRefs) db.reviews],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reviewsRefs)
                    await $_getPrefetchedDataByColumns<
                      CardRow,
                      $CardsTable,
                      ReviewRow,
                      $ReviewsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CardsTableReferences._reviewsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$CardsTableReferences(db, table, p0).reviewsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'card_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      CardRow,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (CardRow, $$CardsTableReferences),
      CardRow,
      PrefetchHooks Function({bool reviewsRefs})
    >;
typedef $$ReviewsTableCreateCompanionBuilder = ReviewsCompanion Function({
  Value<int> id,
  required int cardId,
  required DateTime reviewedAt,
  required int rating,
  required int elapsedDays,
  required int scheduledDaysBefore,
  required double stabilityAfter,
  required double difficultyAfter,
  required String stateAfter,
});
typedef $$ReviewsTableUpdateCompanionBuilder = ReviewsCompanion Function({
  Value<int> id,
  Value<int> cardId,
  Value<DateTime> reviewedAt,
  Value<int> rating,
  Value<int> elapsedDays,
  Value<int> scheduledDaysBefore,
  Value<double> stabilityAfter,
  Value<double> difficultyAfter,
  Value<String> stateAfter,
});

final class $$ReviewsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewsTable, ReviewRow> {
  $$ReviewsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('reviews__card_id__cards__id');

  $$CardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableFilterComposer({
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

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledDaysBefore => $composableBuilder(
    column: $table.scheduledDaysBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stabilityAfter => $composableBuilder(
    column: $table.stabilityAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficultyAfter => $composableBuilder(
    column: $table.difficultyAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => ColumnFilters(column),
  );

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledDaysBefore => $composableBuilder(
    column: $table.scheduledDaysBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stabilityAfter => $composableBuilder(
    column: $table.stabilityAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficultyAfter => $composableBuilder(
    column: $table.difficultyAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<int> get elapsedDays => $composableBuilder(
    column: $table.elapsedDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduledDaysBefore => $composableBuilder(
    column: $table.scheduledDaysBefore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stabilityAfter => $composableBuilder(
    column: $table.stabilityAfter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get difficultyAfter => $composableBuilder(
    column: $table.difficultyAfter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => column,
  );

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewsTable,
          ReviewRow,
          $$ReviewsTableFilterComposer,
          $$ReviewsTableOrderingComposer,
          $$ReviewsTableAnnotationComposer,
          $$ReviewsTableCreateCompanionBuilder,
          $$ReviewsTableUpdateCompanionBuilder,
          (ReviewRow, $$ReviewsTableReferences),
          ReviewRow,
          PrefetchHooks Function({bool cardId})
        > {
  $$ReviewsTableTableManager(_$AppDatabase db, $ReviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<int> elapsedDays = const Value.absent(),
                Value<int> scheduledDaysBefore = const Value.absent(),
                Value<double> stabilityAfter = const Value.absent(),
                Value<double> difficultyAfter = const Value.absent(),
                Value<String> stateAfter = const Value.absent(),
              }) => ReviewsCompanion(
                id: id,
                cardId: cardId,
                reviewedAt: reviewedAt,
                rating: rating,
                elapsedDays: elapsedDays,
                scheduledDaysBefore: scheduledDaysBefore,
                stabilityAfter: stabilityAfter,
                difficultyAfter: difficultyAfter,
                stateAfter: stateAfter,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardId,
                required DateTime reviewedAt,
                required int rating,
                required int elapsedDays,
                required int scheduledDaysBefore,
                required double stabilityAfter,
                required double difficultyAfter,
                required String stateAfter,
              }) => ReviewsCompanion.insert(
                id: id,
                cardId: cardId,
                reviewedAt: reviewedAt,
                rating: rating,
                elapsedDays: elapsedDays,
                scheduledDaysBefore: scheduledDaysBefore,
                stabilityAfter: stabilityAfter,
                difficultyAfter: difficultyAfter,
                stateAfter: stateAfter,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewsTable, ReviewRow>(table),
                  $$ReviewsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$ReviewsTableReferences._cardIdTable(
                          db,
                        ),
                        referencedColumn: $$ReviewsTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewsTable,
      ReviewRow,
      $$ReviewsTableFilterComposer,
      $$ReviewsTableOrderingComposer,
      $$ReviewsTableAnnotationComposer,
      $$ReviewsTableCreateCompanionBuilder,
      $$ReviewsTableUpdateCompanionBuilder,
      (ReviewRow, $$ReviewsTableReferences),
      ReviewRow,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$ProgressTableCreateCompanionBuilder = ProgressCompanion Function({
  required String syllabusItemId,
  Value<int> stageIndex,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ProgressTableUpdateCompanionBuilder = ProgressCompanion Function({
  Value<String> syllabusItemId,
  Value<int> stageIndex,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$ProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syllabusItemId => $composableBuilder(
    column: $table.syllabusItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stageIndex => $composableBuilder(
    column: $table.stageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syllabusItemId => $composableBuilder(
    column: $table.syllabusItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stageIndex => $composableBuilder(
    column: $table.stageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syllabusItemId => $composableBuilder(
    column: $table.syllabusItemId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stageIndex => $composableBuilder(
    column: $table.stageIndex,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressTable,
          ProgressRow,
          $$ProgressTableFilterComposer,
          $$ProgressTableOrderingComposer,
          $$ProgressTableAnnotationComposer,
          $$ProgressTableCreateCompanionBuilder,
          $$ProgressTableUpdateCompanionBuilder,
          (
            ProgressRow,
            BaseReferences<_$AppDatabase, $ProgressTable, ProgressRow>,
          ),
          ProgressRow,
          PrefetchHooks Function()
        > {
  $$ProgressTableTableManager(_$AppDatabase db, $ProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> syllabusItemId = const Value.absent(),
                Value<int> stageIndex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressCompanion(
                syllabusItemId: syllabusItemId,
                stageIndex: stageIndex,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String syllabusItemId,
                Value<int> stageIndex = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProgressCompanion.insert(
                syllabusItemId: syllabusItemId,
                stageIndex: stageIndex,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressTable, ProgressRow>(table),
                  BaseReferences<_$AppDatabase, $ProgressTable, ProgressRow>(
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

typedef $$ProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressTable,
      ProgressRow,
      $$ProgressTableFilterComposer,
      $$ProgressTableOrderingComposer,
      $$ProgressTableAnnotationComposer,
      $$ProgressTableCreateCompanionBuilder,
      $$ProgressTableUpdateCompanionBuilder,
      (ProgressRow, BaseReferences<_$AppDatabase, $ProgressTable, ProgressRow>),
      ProgressRow,
      PrefetchHooks Function()
    >;
typedef $$AttemptsTableCreateCompanionBuilder = AttemptsCompanion Function({
  Value<int> id,
  required String examConfig,
  required String sourceLabel,
  required String sittingLabel,
  required String kind,
  required int durationMin,
  Value<int?> windowMin,
  required DateTime startedAt,
  Value<DateTime?> finishedAt,
  Value<double?> rawScore,
  required double maxScore,
  Value<String?> resultsJson,
  Value<String?> summaryJson,
  required DateTime createdAt,
});
typedef $$AttemptsTableUpdateCompanionBuilder = AttemptsCompanion Function({
  Value<int> id,
  Value<String> examConfig,
  Value<String> sourceLabel,
  Value<String> sittingLabel,
  Value<String> kind,
  Value<int> durationMin,
  Value<int?> windowMin,
  Value<DateTime> startedAt,
  Value<DateTime?> finishedAt,
  Value<double?> rawScore,
  Value<double> maxScore,
  Value<String?> resultsJson,
  Value<String?> summaryJson,
  Value<DateTime> createdAt,
});

class $$AttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableFilterComposer({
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

  ColumnFilters<String> get examConfig => $composableBuilder(
    column: $table.examConfig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sittingLabel => $composableBuilder(
    column: $table.sittingLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windowMin => $composableBuilder(
    column: $table.windowMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rawScore => $composableBuilder(
    column: $table.rawScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxScore => $composableBuilder(
    column: $table.maxScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultsJson => $composableBuilder(
    column: $table.resultsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get examConfig => $composableBuilder(
    column: $table.examConfig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sittingLabel => $composableBuilder(
    column: $table.sittingLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowMin => $composableBuilder(
    column: $table.windowMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rawScore => $composableBuilder(
    column: $table.rawScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxScore => $composableBuilder(
    column: $table.maxScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultsJson => $composableBuilder(
    column: $table.resultsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get examConfig => $composableBuilder(
    column: $table.examConfig,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sittingLabel => $composableBuilder(
    column: $table.sittingLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get windowMin =>
      $composableBuilder(column: $table.windowMin, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rawScore =>
      $composableBuilder(column: $table.rawScore, builder: (column) => column);

  GeneratedColumn<double> get maxScore =>
      $composableBuilder(column: $table.maxScore, builder: (column) => column);

  GeneratedColumn<String> get resultsJson => $composableBuilder(
    column: $table.resultsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttemptsTable,
          AttemptRow,
          $$AttemptsTableFilterComposer,
          $$AttemptsTableOrderingComposer,
          $$AttemptsTableAnnotationComposer,
          $$AttemptsTableCreateCompanionBuilder,
          $$AttemptsTableUpdateCompanionBuilder,
          (
            AttemptRow,
            BaseReferences<_$AppDatabase, $AttemptsTable, AttemptRow>,
          ),
          AttemptRow,
          PrefetchHooks Function()
        > {
  $$AttemptsTableTableManager(_$AppDatabase db, $AttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> examConfig = const Value.absent(),
                Value<String> sourceLabel = const Value.absent(),
                Value<String> sittingLabel = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> durationMin = const Value.absent(),
                Value<int?> windowMin = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<double?> rawScore = const Value.absent(),
                Value<double> maxScore = const Value.absent(),
                Value<String?> resultsJson = const Value.absent(),
                Value<String?> summaryJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AttemptsCompanion(
                id: id,
                examConfig: examConfig,
                sourceLabel: sourceLabel,
                sittingLabel: sittingLabel,
                kind: kind,
                durationMin: durationMin,
                windowMin: windowMin,
                startedAt: startedAt,
                finishedAt: finishedAt,
                rawScore: rawScore,
                maxScore: maxScore,
                resultsJson: resultsJson,
                summaryJson: summaryJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String examConfig,
                required String sourceLabel,
                required String sittingLabel,
                required String kind,
                required int durationMin,
                Value<int?> windowMin = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<double?> rawScore = const Value.absent(),
                required double maxScore,
                Value<String?> resultsJson = const Value.absent(),
                Value<String?> summaryJson = const Value.absent(),
                required DateTime createdAt,
              }) => AttemptsCompanion.insert(
                id: id,
                examConfig: examConfig,
                sourceLabel: sourceLabel,
                sittingLabel: sittingLabel,
                kind: kind,
                durationMin: durationMin,
                windowMin: windowMin,
                startedAt: startedAt,
                finishedAt: finishedAt,
                rawScore: rawScore,
                maxScore: maxScore,
                resultsJson: resultsJson,
                summaryJson: summaryJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttemptsTable, AttemptRow>(table),
                  BaseReferences<_$AppDatabase, $AttemptsTable, AttemptRow>(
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

typedef $$AttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttemptsTable,
      AttemptRow,
      $$AttemptsTableFilterComposer,
      $$AttemptsTableOrderingComposer,
      $$AttemptsTableAnnotationComposer,
      $$AttemptsTableCreateCompanionBuilder,
      $$AttemptsTableUpdateCompanionBuilder,
      (AttemptRow, BaseReferences<_$AppDatabase, $AttemptsTable, AttemptRow>),
      AttemptRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String valueJson,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> valueJson,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$EntitlementTableCreateCompanionBuilder =
    EntitlementCompanion Function({
      Value<int> id,
      Value<bool> premiumEnabled,
      Value<bool> oneTimeUnlockOwned,
      required DateTime firstInstallAt,
      Value<String> cohortFlag,
      required DateTime updatedAt,
    });
typedef $$EntitlementTableUpdateCompanionBuilder =
    EntitlementCompanion Function({
      Value<int> id,
      Value<bool> premiumEnabled,
      Value<bool> oneTimeUnlockOwned,
      Value<DateTime> firstInstallAt,
      Value<String> cohortFlag,
      Value<DateTime> updatedAt,
    });

class $$EntitlementTableFilterComposer
    extends Composer<_$AppDatabase, $EntitlementTable> {
  $$EntitlementTableFilterComposer({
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

  ColumnFilters<bool> get premiumEnabled => $composableBuilder(
    column: $table.premiumEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get oneTimeUnlockOwned => $composableBuilder(
    column: $table.oneTimeUnlockOwned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstInstallAt => $composableBuilder(
    column: $table.firstInstallAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cohortFlag => $composableBuilder(
    column: $table.cohortFlag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntitlementTableOrderingComposer
    extends Composer<_$AppDatabase, $EntitlementTable> {
  $$EntitlementTableOrderingComposer({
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

  ColumnOrderings<bool> get premiumEnabled => $composableBuilder(
    column: $table.premiumEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get oneTimeUnlockOwned => $composableBuilder(
    column: $table.oneTimeUnlockOwned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstInstallAt => $composableBuilder(
    column: $table.firstInstallAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cohortFlag => $composableBuilder(
    column: $table.cohortFlag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntitlementTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntitlementTable> {
  $$EntitlementTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get premiumEnabled => $composableBuilder(
    column: $table.premiumEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get oneTimeUnlockOwned => $composableBuilder(
    column: $table.oneTimeUnlockOwned,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstInstallAt => $composableBuilder(
    column: $table.firstInstallAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cohortFlag => $composableBuilder(
    column: $table.cohortFlag,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EntitlementTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntitlementTable,
          EntitlementRow,
          $$EntitlementTableFilterComposer,
          $$EntitlementTableOrderingComposer,
          $$EntitlementTableAnnotationComposer,
          $$EntitlementTableCreateCompanionBuilder,
          $$EntitlementTableUpdateCompanionBuilder,
          (
            EntitlementRow,
            BaseReferences<_$AppDatabase, $EntitlementTable, EntitlementRow>,
          ),
          EntitlementRow,
          PrefetchHooks Function()
        > {
  $$EntitlementTableTableManager(_$AppDatabase db, $EntitlementTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntitlementTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntitlementTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntitlementTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> premiumEnabled = const Value.absent(),
                Value<bool> oneTimeUnlockOwned = const Value.absent(),
                Value<DateTime> firstInstallAt = const Value.absent(),
                Value<String> cohortFlag = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => EntitlementCompanion(
                id: id,
                premiumEnabled: premiumEnabled,
                oneTimeUnlockOwned: oneTimeUnlockOwned,
                firstInstallAt: firstInstallAt,
                cohortFlag: cohortFlag,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> premiumEnabled = const Value.absent(),
                Value<bool> oneTimeUnlockOwned = const Value.absent(),
                required DateTime firstInstallAt,
                Value<String> cohortFlag = const Value.absent(),
                required DateTime updatedAt,
              }) => EntitlementCompanion.insert(
                id: id,
                premiumEnabled: premiumEnabled,
                oneTimeUnlockOwned: oneTimeUnlockOwned,
                firstInstallAt: firstInstallAt,
                cohortFlag: cohortFlag,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntitlementTable, EntitlementRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EntitlementTable,
                    EntitlementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntitlementTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntitlementTable,
      EntitlementRow,
      $$EntitlementTableFilterComposer,
      $$EntitlementTableOrderingComposer,
      $$EntitlementTableAnnotationComposer,
      $$EntitlementTableCreateCompanionBuilder,
      $$EntitlementTableUpdateCompanionBuilder,
      (
        EntitlementRow,
        BaseReferences<_$AppDatabase, $EntitlementTable, EntitlementRow>,
      ),
      EntitlementRow,
      PrefetchHooks Function()
    >;
typedef $$QuestionsTableCreateCompanionBuilder = QuestionsCompanion Function({
  required String id,
  required String exam,
  Value<int> examMask,
  required String subject,
  required String chapterId,
  Value<String?> topicId,
  Value<String?> conceptId,
  required String type,
  required int difficulty,
  required String stemJson,
  Value<String?> optionsJson,
  required String answerJson,
  Value<String?> solutionJson,
  Value<String?> explanation,
  Value<String> tagsJson,
  Value<String> source,
  Value<bool> isParametric,
  Value<String?> templateId,
  Value<String?> parentId,
  Value<String> status,
  Value<int> version,
  Value<String?> canonicalHash,
  Value<int> randomKey,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$QuestionsTableUpdateCompanionBuilder = QuestionsCompanion Function({
  Value<String> id,
  Value<String> exam,
  Value<int> examMask,
  Value<String> subject,
  Value<String> chapterId,
  Value<String?> topicId,
  Value<String?> conceptId,
  Value<String> type,
  Value<int> difficulty,
  Value<String> stemJson,
  Value<String?> optionsJson,
  Value<String> answerJson,
  Value<String?> solutionJson,
  Value<String?> explanation,
  Value<String> tagsJson,
  Value<String> source,
  Value<bool> isParametric,
  Value<String?> templateId,
  Value<String?> parentId,
  Value<String> status,
  Value<int> version,
  Value<String?> canonicalHash,
  Value<int> randomKey,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$QuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get examMask => $composableBuilder(
    column: $table.examMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stemJson => $composableBuilder(
    column: $table.stemJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get solutionJson => $composableBuilder(
    column: $table.solutionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isParametric => $composableBuilder(
    column: $table.isParametric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalHash => $composableBuilder(
    column: $table.canonicalHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get randomKey => $composableBuilder(
    column: $table.randomKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get examMask => $composableBuilder(
    column: $table.examMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stemJson => $composableBuilder(
    column: $table.stemJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get solutionJson => $composableBuilder(
    column: $table.solutionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isParametric => $composableBuilder(
    column: $table.isParametric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalHash => $composableBuilder(
    column: $table.canonicalHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get randomKey => $composableBuilder(
    column: $table.randomKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exam =>
      $composableBuilder(column: $table.exam, builder: (column) => column);

  GeneratedColumn<int> get examMask =>
      $composableBuilder(column: $table.examMask, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stemJson =>
      $composableBuilder(column: $table.stemJson, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get answerJson => $composableBuilder(
    column: $table.answerJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get solutionJson => $composableBuilder(
    column: $table.solutionJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get isParametric => $composableBuilder(
    column: $table.isParametric,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get canonicalHash => $composableBuilder(
    column: $table.canonicalHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get randomKey =>
      $composableBuilder(column: $table.randomKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$QuestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionsTable,
          QuestionRow,
          $$QuestionsTableFilterComposer,
          $$QuestionsTableOrderingComposer,
          $$QuestionsTableAnnotationComposer,
          $$QuestionsTableCreateCompanionBuilder,
          $$QuestionsTableUpdateCompanionBuilder,
          (
            QuestionRow,
            BaseReferences<_$AppDatabase, $QuestionsTable, QuestionRow>,
          ),
          QuestionRow,
          PrefetchHooks Function()
        > {
  $$QuestionsTableTableManager(_$AppDatabase db, $QuestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> exam = const Value.absent(),
                Value<int> examMask = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<String?> topicId = const Value.absent(),
                Value<String?> conceptId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<String> stemJson = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<String> answerJson = const Value.absent(),
                Value<String?> solutionJson = const Value.absent(),
                Value<String?> explanation = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> isParametric = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> canonicalHash = const Value.absent(),
                Value<int> randomKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionsCompanion(
                id: id,
                exam: exam,
                examMask: examMask,
                subject: subject,
                chapterId: chapterId,
                topicId: topicId,
                conceptId: conceptId,
                type: type,
                difficulty: difficulty,
                stemJson: stemJson,
                optionsJson: optionsJson,
                answerJson: answerJson,
                solutionJson: solutionJson,
                explanation: explanation,
                tagsJson: tagsJson,
                source: source,
                isParametric: isParametric,
                templateId: templateId,
                parentId: parentId,
                status: status,
                version: version,
                canonicalHash: canonicalHash,
                randomKey: randomKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String exam,
                Value<int> examMask = const Value.absent(),
                required String subject,
                required String chapterId,
                Value<String?> topicId = const Value.absent(),
                Value<String?> conceptId = const Value.absent(),
                required String type,
                required int difficulty,
                required String stemJson,
                Value<String?> optionsJson = const Value.absent(),
                required String answerJson,
                Value<String?> solutionJson = const Value.absent(),
                Value<String?> explanation = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> isParametric = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> canonicalHash = const Value.absent(),
                Value<int> randomKey = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => QuestionsCompanion.insert(
                id: id,
                exam: exam,
                examMask: examMask,
                subject: subject,
                chapterId: chapterId,
                topicId: topicId,
                conceptId: conceptId,
                type: type,
                difficulty: difficulty,
                stemJson: stemJson,
                optionsJson: optionsJson,
                answerJson: answerJson,
                solutionJson: solutionJson,
                explanation: explanation,
                tagsJson: tagsJson,
                source: source,
                isParametric: isParametric,
                templateId: templateId,
                parentId: parentId,
                status: status,
                version: version,
                canonicalHash: canonicalHash,
                randomKey: randomKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionsTable, QuestionRow>(table),
                  BaseReferences<_$AppDatabase, $QuestionsTable, QuestionRow>(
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

typedef $$QuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionsTable,
      QuestionRow,
      $$QuestionsTableFilterComposer,
      $$QuestionsTableOrderingComposer,
      $$QuestionsTableAnnotationComposer,
      $$QuestionsTableCreateCompanionBuilder,
      $$QuestionsTableUpdateCompanionBuilder,
      (
        QuestionRow,
        BaseReferences<_$AppDatabase, $QuestionsTable, QuestionRow>,
      ),
      QuestionRow,
      PrefetchHooks Function()
    >;
typedef $$QuestionAttemptsTableCreateCompanionBuilder =
    QuestionAttemptsCompanion Function({
      Value<int> id,
      Value<String?> sessionId,
      required String questionId,
      required String subject,
      required String chapterId,
      Value<String?> topicId,
      Value<String?> conceptId,
      required String type,
      required int difficulty,
      Value<String?> userAnswerJson,
      required bool correct,
      Value<double> score,
      Value<bool> partialCredit,
      Value<int> timeSpentMs,
      Value<String> mode,
      Value<String?> exam,
      Value<String?> errorTag,
      required DateTime createdAt,
    });
typedef $$QuestionAttemptsTableUpdateCompanionBuilder =
    QuestionAttemptsCompanion Function({
      Value<int> id,
      Value<String?> sessionId,
      Value<String> questionId,
      Value<String> subject,
      Value<String> chapterId,
      Value<String?> topicId,
      Value<String?> conceptId,
      Value<String> type,
      Value<int> difficulty,
      Value<String?> userAnswerJson,
      Value<bool> correct,
      Value<double> score,
      Value<bool> partialCredit,
      Value<int> timeSpentMs,
      Value<String> mode,
      Value<String?> exam,
      Value<String?> errorTag,
      Value<DateTime> createdAt,
    });

class $$QuestionAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionAttemptsTable> {
  $$QuestionAttemptsTableFilterComposer({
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

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAnswerJson => $composableBuilder(
    column: $table.userAnswerJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get partialCredit => $composableBuilder(
    column: $table.partialCredit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeSpentMs => $composableBuilder(
    column: $table.timeSpentMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorTag => $composableBuilder(
    column: $table.errorTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuestionAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionAttemptsTable> {
  $$QuestionAttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conceptId => $composableBuilder(
    column: $table.conceptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAnswerJson => $composableBuilder(
    column: $table.userAnswerJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get partialCredit => $composableBuilder(
    column: $table.partialCredit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeSpentMs => $composableBuilder(
    column: $table.timeSpentMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorTag => $composableBuilder(
    column: $table.errorTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuestionAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionAttemptsTable> {
  $$QuestionAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get conceptId =>
      $composableBuilder(column: $table.conceptId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userAnswerJson => $composableBuilder(
    column: $table.userAnswerJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<bool> get partialCredit => $composableBuilder(
    column: $table.partialCredit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timeSpentMs => $composableBuilder(
    column: $table.timeSpentMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get exam =>
      $composableBuilder(column: $table.exam, builder: (column) => column);

  GeneratedColumn<String> get errorTag =>
      $composableBuilder(column: $table.errorTag, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$QuestionAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionAttemptsTable,
          QuestionAttemptRow,
          $$QuestionAttemptsTableFilterComposer,
          $$QuestionAttemptsTableOrderingComposer,
          $$QuestionAttemptsTableAnnotationComposer,
          $$QuestionAttemptsTableCreateCompanionBuilder,
          $$QuestionAttemptsTableUpdateCompanionBuilder,
          (
            QuestionAttemptRow,
            BaseReferences<
              _$AppDatabase,
              $QuestionAttemptsTable,
              QuestionAttemptRow
            >,
          ),
          QuestionAttemptRow,
          PrefetchHooks Function()
        > {
  $$QuestionAttemptsTableTableManager(
    _$AppDatabase db,
    $QuestionAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<String?> topicId = const Value.absent(),
                Value<String?> conceptId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<String?> userAnswerJson = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<bool> partialCredit = const Value.absent(),
                Value<int> timeSpentMs = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> exam = const Value.absent(),
                Value<String?> errorTag = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => QuestionAttemptsCompanion(
                id: id,
                sessionId: sessionId,
                questionId: questionId,
                subject: subject,
                chapterId: chapterId,
                topicId: topicId,
                conceptId: conceptId,
                type: type,
                difficulty: difficulty,
                userAnswerJson: userAnswerJson,
                correct: correct,
                score: score,
                partialCredit: partialCredit,
                timeSpentMs: timeSpentMs,
                mode: mode,
                exam: exam,
                errorTag: errorTag,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                required String questionId,
                required String subject,
                required String chapterId,
                Value<String?> topicId = const Value.absent(),
                Value<String?> conceptId = const Value.absent(),
                required String type,
                required int difficulty,
                Value<String?> userAnswerJson = const Value.absent(),
                required bool correct,
                Value<double> score = const Value.absent(),
                Value<bool> partialCredit = const Value.absent(),
                Value<int> timeSpentMs = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> exam = const Value.absent(),
                Value<String?> errorTag = const Value.absent(),
                required DateTime createdAt,
              }) => QuestionAttemptsCompanion.insert(
                id: id,
                sessionId: sessionId,
                questionId: questionId,
                subject: subject,
                chapterId: chapterId,
                topicId: topicId,
                conceptId: conceptId,
                type: type,
                difficulty: difficulty,
                userAnswerJson: userAnswerJson,
                correct: correct,
                score: score,
                partialCredit: partialCredit,
                timeSpentMs: timeSpentMs,
                mode: mode,
                exam: exam,
                errorTag: errorTag,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionAttemptsTable, QuestionAttemptRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $QuestionAttemptsTable,
                    QuestionAttemptRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuestionAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionAttemptsTable,
      QuestionAttemptRow,
      $$QuestionAttemptsTableFilterComposer,
      $$QuestionAttemptsTableOrderingComposer,
      $$QuestionAttemptsTableAnnotationComposer,
      $$QuestionAttemptsTableCreateCompanionBuilder,
      $$QuestionAttemptsTableUpdateCompanionBuilder,
      (
        QuestionAttemptRow,
        BaseReferences<
          _$AppDatabase,
          $QuestionAttemptsTable,
          QuestionAttemptRow
        >,
      ),
      QuestionAttemptRow,
      PrefetchHooks Function()
    >;
typedef $$TestSessionsTableCreateCompanionBuilder =
    TestSessionsCompanion Function({
      required String id,
      required String mode,
      required String exam,
      Value<String?> patternId,
      Value<String> configJson,
      Value<String> questionIdsJson,
      Value<String> state,
      required DateTime createdAt,
      Value<DateTime?> startedAt,
      Value<DateTime?> submittedAt,
      Value<double?> scoreRaw,
      Value<double?> scoreMax,
      Value<int> rowid,
    });
typedef $$TestSessionsTableUpdateCompanionBuilder =
    TestSessionsCompanion Function({
      Value<String> id,
      Value<String> mode,
      Value<String> exam,
      Value<String?> patternId,
      Value<String> configJson,
      Value<String> questionIdsJson,
      Value<String> state,
      Value<DateTime> createdAt,
      Value<DateTime?> startedAt,
      Value<DateTime?> submittedAt,
      Value<double?> scoreRaw,
      Value<double?> scoreMax,
      Value<int> rowid,
    });

class $$TestSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $TestSessionsTable> {
  $$TestSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patternId => $composableBuilder(
    column: $table.patternId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionIdsJson => $composableBuilder(
    column: $table.questionIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scoreRaw => $composableBuilder(
    column: $table.scoreRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scoreMax => $composableBuilder(
    column: $table.scoreMax,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TestSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TestSessionsTable> {
  $$TestSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patternId => $composableBuilder(
    column: $table.patternId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionIdsJson => $composableBuilder(
    column: $table.questionIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scoreRaw => $composableBuilder(
    column: $table.scoreRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scoreMax => $composableBuilder(
    column: $table.scoreMax,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TestSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TestSessionsTable> {
  $$TestSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get exam =>
      $composableBuilder(column: $table.exam, builder: (column) => column);

  GeneratedColumn<String> get patternId =>
      $composableBuilder(column: $table.patternId, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionIdsJson => $composableBuilder(
    column: $table.questionIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scoreRaw =>
      $composableBuilder(column: $table.scoreRaw, builder: (column) => column);

  GeneratedColumn<double> get scoreMax =>
      $composableBuilder(column: $table.scoreMax, builder: (column) => column);
}

class $$TestSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TestSessionsTable,
          TestSessionRow,
          $$TestSessionsTableFilterComposer,
          $$TestSessionsTableOrderingComposer,
          $$TestSessionsTableAnnotationComposer,
          $$TestSessionsTableCreateCompanionBuilder,
          $$TestSessionsTableUpdateCompanionBuilder,
          (
            TestSessionRow,
            BaseReferences<_$AppDatabase, $TestSessionsTable, TestSessionRow>,
          ),
          TestSessionRow,
          PrefetchHooks Function()
        > {
  $$TestSessionsTableTableManager(_$AppDatabase db, $TestSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TestSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TestSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TestSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> exam = const Value.absent(),
                Value<String?> patternId = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<String> questionIdsJson = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> submittedAt = const Value.absent(),
                Value<double?> scoreRaw = const Value.absent(),
                Value<double?> scoreMax = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TestSessionsCompanion(
                id: id,
                mode: mode,
                exam: exam,
                patternId: patternId,
                configJson: configJson,
                questionIdsJson: questionIdsJson,
                state: state,
                createdAt: createdAt,
                startedAt: startedAt,
                submittedAt: submittedAt,
                scoreRaw: scoreRaw,
                scoreMax: scoreMax,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mode,
                required String exam,
                Value<String?> patternId = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<String> questionIdsJson = const Value.absent(),
                Value<String> state = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> submittedAt = const Value.absent(),
                Value<double?> scoreRaw = const Value.absent(),
                Value<double?> scoreMax = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TestSessionsCompanion.insert(
                id: id,
                mode: mode,
                exam: exam,
                patternId: patternId,
                configJson: configJson,
                questionIdsJson: questionIdsJson,
                state: state,
                createdAt: createdAt,
                startedAt: startedAt,
                submittedAt: submittedAt,
                scoreRaw: scoreRaw,
                scoreMax: scoreMax,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TestSessionsTable, TestSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TestSessionsTable,
                    TestSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TestSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TestSessionsTable,
      TestSessionRow,
      $$TestSessionsTableFilterComposer,
      $$TestSessionsTableOrderingComposer,
      $$TestSessionsTableAnnotationComposer,
      $$TestSessionsTableCreateCompanionBuilder,
      $$TestSessionsTableUpdateCompanionBuilder,
      (
        TestSessionRow,
        BaseReferences<_$AppDatabase, $TestSessionsTable, TestSessionRow>,
      ),
      TestSessionRow,
      PrefetchHooks Function()
    >;
typedef $$TopicStatsTableCreateCompanionBuilder = TopicStatsCompanion Function({
  required String topicId,
  Value<double> mastery,
  Value<double> confidence,
  Value<int> attemptsCount,
  Value<int> correctCount,
  Value<int> streakCorrect,
  Value<int> streakWrong,
  Value<int> avgTimeMs,
  Value<DateTime?> lastSeenAt,
  Value<DateTime?> lastCorrectAt,
  Value<double> scoreCache,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$TopicStatsTableUpdateCompanionBuilder = TopicStatsCompanion Function({
  Value<String> topicId,
  Value<double> mastery,
  Value<double> confidence,
  Value<int> attemptsCount,
  Value<int> correctCount,
  Value<int> streakCorrect,
  Value<int> streakWrong,
  Value<int> avgTimeMs,
  Value<DateTime?> lastSeenAt,
  Value<DateTime?> lastCorrectAt,
  Value<double> scoreCache,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$TopicStatsTableFilterComposer
    extends Composer<_$AppDatabase, $TopicStatsTable> {
  $$TopicStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakCorrect => $composableBuilder(
    column: $table.streakCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakWrong => $composableBuilder(
    column: $table.streakWrong,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avgTimeMs => $composableBuilder(
    column: $table.avgTimeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCorrectAt => $composableBuilder(
    column: $table.lastCorrectAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scoreCache => $composableBuilder(
    column: $table.scoreCache,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TopicStatsTableOrderingComposer
    extends Composer<_$AppDatabase, $TopicStatsTable> {
  $$TopicStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakCorrect => $composableBuilder(
    column: $table.streakCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakWrong => $composableBuilder(
    column: $table.streakWrong,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avgTimeMs => $composableBuilder(
    column: $table.avgTimeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCorrectAt => $composableBuilder(
    column: $table.lastCorrectAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scoreCache => $composableBuilder(
    column: $table.scoreCache,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TopicStatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TopicStatsTable> {
  $$TopicStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<double> get mastery =>
      $composableBuilder(column: $table.mastery, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptsCount => $composableBuilder(
    column: $table.attemptsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakCorrect => $composableBuilder(
    column: $table.streakCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakWrong => $composableBuilder(
    column: $table.streakWrong,
    builder: (column) => column,
  );

  GeneratedColumn<int> get avgTimeMs =>
      $composableBuilder(column: $table.avgTimeMs, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastCorrectAt => $composableBuilder(
    column: $table.lastCorrectAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scoreCache => $composableBuilder(
    column: $table.scoreCache,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TopicStatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TopicStatsTable,
          TopicStatRow,
          $$TopicStatsTableFilterComposer,
          $$TopicStatsTableOrderingComposer,
          $$TopicStatsTableAnnotationComposer,
          $$TopicStatsTableCreateCompanionBuilder,
          $$TopicStatsTableUpdateCompanionBuilder,
          (
            TopicStatRow,
            BaseReferences<_$AppDatabase, $TopicStatsTable, TopicStatRow>,
          ),
          TopicStatRow,
          PrefetchHooks Function()
        > {
  $$TopicStatsTableTableManager(_$AppDatabase db, $TopicStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TopicStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TopicStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TopicStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> topicId = const Value.absent(),
                Value<double> mastery = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<int> attemptsCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> streakCorrect = const Value.absent(),
                Value<int> streakWrong = const Value.absent(),
                Value<int> avgTimeMs = const Value.absent(),
                Value<DateTime?> lastSeenAt = const Value.absent(),
                Value<DateTime?> lastCorrectAt = const Value.absent(),
                Value<double> scoreCache = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicStatsCompanion(
                topicId: topicId,
                mastery: mastery,
                confidence: confidence,
                attemptsCount: attemptsCount,
                correctCount: correctCount,
                streakCorrect: streakCorrect,
                streakWrong: streakWrong,
                avgTimeMs: avgTimeMs,
                lastSeenAt: lastSeenAt,
                lastCorrectAt: lastCorrectAt,
                scoreCache: scoreCache,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String topicId,
                Value<double> mastery = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<int> attemptsCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> streakCorrect = const Value.absent(),
                Value<int> streakWrong = const Value.absent(),
                Value<int> avgTimeMs = const Value.absent(),
                Value<DateTime?> lastSeenAt = const Value.absent(),
                Value<DateTime?> lastCorrectAt = const Value.absent(),
                Value<double> scoreCache = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TopicStatsCompanion.insert(
                topicId: topicId,
                mastery: mastery,
                confidence: confidence,
                attemptsCount: attemptsCount,
                correctCount: correctCount,
                streakCorrect: streakCorrect,
                streakWrong: streakWrong,
                avgTimeMs: avgTimeMs,
                lastSeenAt: lastSeenAt,
                lastCorrectAt: lastCorrectAt,
                scoreCache: scoreCache,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TopicStatsTable, TopicStatRow>(table),
                  BaseReferences<_$AppDatabase, $TopicStatsTable, TopicStatRow>(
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

typedef $$TopicStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TopicStatsTable,
      TopicStatRow,
      $$TopicStatsTableFilterComposer,
      $$TopicStatsTableOrderingComposer,
      $$TopicStatsTableAnnotationComposer,
      $$TopicStatsTableCreateCompanionBuilder,
      $$TopicStatsTableUpdateCompanionBuilder,
      (
        TopicStatRow,
        BaseReferences<_$AppDatabase, $TopicStatsTable, TopicStatRow>,
      ),
      TopicStatRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$ReviewsTableTableManager get reviews =>
      $$ReviewsTableTableManager(_db, _db.reviews);
  $$ProgressTableTableManager get progress =>
      $$ProgressTableTableManager(_db, _db.progress);
  $$AttemptsTableTableManager get attempts =>
      $$AttemptsTableTableManager(_db, _db.attempts);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$EntitlementTableTableManager get entitlement =>
      $$EntitlementTableTableManager(_db, _db.entitlement);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db, _db.questions);
  $$QuestionAttemptsTableTableManager get questionAttempts =>
      $$QuestionAttemptsTableTableManager(_db, _db.questionAttempts);
  $$TestSessionsTableTableManager get testSessions =>
      $$TestSessionsTableTableManager(_db, _db.testSessions);
  $$TopicStatsTableTableManager get topicStats =>
      $$TopicStatsTableTableManager(_db, _db.topicStats);
}
