// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_db.dart';

// ignore_for_file: type=lint
class Items extends Table with TableInfo<Items, ItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Items(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (type IN (\'task\', \'habit\', \'goal\'))',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 2 CHECK (priority BETWEEN 1 AND 3)',
    defaultValue: const CustomExpression('2'),
  );
  static const VerificationMeta _isMandatoryMeta = const VerificationMeta(
    'isMandatory',
  );
  late final GeneratedColumn<int> isMandatory = GeneratedColumn<int>(
    'is_mandatory',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_mandatory IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  late final GeneratedColumn<String> dueDay = GeneratedColumn<String>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (due_day GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  late final GeneratedColumn<String> startDay = GeneratedColumn<String>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (start_day GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _archivedDayMeta = const VerificationMeta(
    'archivedDay',
  );
  late final GeneratedColumn<String> archivedDay = GeneratedColumn<String>(
    'archived_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (archived_day GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _deletedDayMeta = const VerificationMeta(
    'deletedDay',
  );
  late final GeneratedColumn<String> deletedDay = GeneratedColumn<String>(
    'deleted_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (deleted_day GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  late final GeneratedColumn<int> line = GeneratedColumn<int>(
    'line',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (line >= 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    description,
    priority,
    isMandatory,
    dueDay,
    startDay,
    archivedDay,
    deletedDay,
    createdAt,
    updatedAt,
    line,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('is_mandatory')) {
      context.handle(
        _isMandatoryMeta,
        isMandatory.isAcceptableOrUnknown(
          data['is_mandatory']!,
          _isMandatoryMeta,
        ),
      );
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('archived_day')) {
      context.handle(
        _archivedDayMeta,
        archivedDay.isAcceptableOrUnknown(
          data['archived_day']!,
          _archivedDayMeta,
        ),
      );
    }
    if (data.containsKey('deleted_day')) {
      context.handle(
        _deletedDayMeta,
        deletedDay.isAcceptableOrUnknown(data['deleted_day']!, _deletedDayMeta),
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
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      isMandatory: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_mandatory'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_day'],
      ),
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_day'],
      )!,
      archivedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_day'],
      ),
      deletedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_day'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line'],
      ),
    );
  }

  @override
  Items createAlias(String alias) {
    return Items(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(length(title) <= 200 AND(deleted_day IS NOT NULL OR length(trim(title)) > 0))',
    'CHECK((type = \'habit\' AND due_day IS NULL AND is_mandatory = 0)OR(type <> \'habit\' AND due_day IS NOT NULL AND archived_day IS NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ItemRow extends DataClass implements Insertable<ItemRow> {
  final String id;
  final String type;
  final String title;
  final String description;
  final int priority;
  final int isMandatory;

  /// Görevde planlanan gün, hedefte bitiş günü.
  final String? dueDay;
  final String startDay;
  final String? archivedDay;
  final String? deletedDay;
  final int createdAt;
  final int updatedAt;

  /// Ajanda sayfasında yazıldığı satır, 0'dan başlar; due_day sayfasına aittir.
  final int? line;
  const ItemRow({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.priority,
    required this.isMandatory,
    this.dueDay,
    required this.startDay,
    this.archivedDay,
    this.deletedDay,
    required this.createdAt,
    required this.updatedAt,
    this.line,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['priority'] = Variable<int>(priority);
    map['is_mandatory'] = Variable<int>(isMandatory);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<String>(dueDay);
    }
    map['start_day'] = Variable<String>(startDay);
    if (!nullToAbsent || archivedDay != null) {
      map['archived_day'] = Variable<String>(archivedDay);
    }
    if (!nullToAbsent || deletedDay != null) {
      map['deleted_day'] = Variable<String>(deletedDay);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || line != null) {
      map['line'] = Variable<int>(line);
    }
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      description: Value(description),
      priority: Value(priority),
      isMandatory: Value(isMandatory),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      startDay: Value(startDay),
      archivedDay: archivedDay == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedDay),
      deletedDay: deletedDay == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedDay),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      line: line == null && nullToAbsent ? const Value.absent() : Value(line),
    );
  }

  factory ItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      priority: serializer.fromJson<int>(json['priority']),
      isMandatory: serializer.fromJson<int>(json['is_mandatory']),
      dueDay: serializer.fromJson<String?>(json['due_day']),
      startDay: serializer.fromJson<String>(json['start_day']),
      archivedDay: serializer.fromJson<String?>(json['archived_day']),
      deletedDay: serializer.fromJson<String?>(json['deleted_day']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      line: serializer.fromJson<int?>(json['line']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'priority': serializer.toJson<int>(priority),
      'is_mandatory': serializer.toJson<int>(isMandatory),
      'due_day': serializer.toJson<String?>(dueDay),
      'start_day': serializer.toJson<String>(startDay),
      'archived_day': serializer.toJson<String?>(archivedDay),
      'deleted_day': serializer.toJson<String?>(deletedDay),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'line': serializer.toJson<int?>(line),
    };
  }

  ItemRow copyWith({
    String? id,
    String? type,
    String? title,
    String? description,
    int? priority,
    int? isMandatory,
    Value<String?> dueDay = const Value.absent(),
    String? startDay,
    Value<String?> archivedDay = const Value.absent(),
    Value<String?> deletedDay = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> line = const Value.absent(),
  }) => ItemRow(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    description: description ?? this.description,
    priority: priority ?? this.priority,
    isMandatory: isMandatory ?? this.isMandatory,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    startDay: startDay ?? this.startDay,
    archivedDay: archivedDay.present ? archivedDay.value : this.archivedDay,
    deletedDay: deletedDay.present ? deletedDay.value : this.deletedDay,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    line: line.present ? line.value : this.line,
  );
  ItemRow copyWithCompanion(ItemsCompanion data) {
    return ItemRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      priority: data.priority.present ? data.priority.value : this.priority,
      isMandatory: data.isMandatory.present
          ? data.isMandatory.value
          : this.isMandatory,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      archivedDay: data.archivedDay.present
          ? data.archivedDay.value
          : this.archivedDay,
      deletedDay: data.deletedDay.present
          ? data.deletedDay.value
          : this.deletedDay,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      line: data.line.present ? data.line.value : this.line,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('isMandatory: $isMandatory, ')
          ..write('dueDay: $dueDay, ')
          ..write('startDay: $startDay, ')
          ..write('archivedDay: $archivedDay, ')
          ..write('deletedDay: $deletedDay, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('line: $line')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    description,
    priority,
    isMandatory,
    dueDay,
    startDay,
    archivedDay,
    deletedDay,
    createdAt,
    updatedAt,
    line,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.description == this.description &&
          other.priority == this.priority &&
          other.isMandatory == this.isMandatory &&
          other.dueDay == this.dueDay &&
          other.startDay == this.startDay &&
          other.archivedDay == this.archivedDay &&
          other.deletedDay == this.deletedDay &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.line == this.line);
}

class ItemsCompanion extends UpdateCompanion<ItemRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String> description;
  final Value<int> priority;
  final Value<int> isMandatory;
  final Value<String?> dueDay;
  final Value<String> startDay;
  final Value<String?> archivedDay;
  final Value<String?> deletedDay;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> line;
  final Value<int> rowid;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.priority = const Value.absent(),
    this.isMandatory = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.startDay = const Value.absent(),
    this.archivedDay = const Value.absent(),
    this.deletedDay = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.line = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String id,
    required String type,
    required String title,
    this.description = const Value.absent(),
    this.priority = const Value.absent(),
    this.isMandatory = const Value.absent(),
    this.dueDay = const Value.absent(),
    required String startDay,
    this.archivedDay = const Value.absent(),
    this.deletedDay = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.line = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       title = Value(title),
       startDay = Value(startDay),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ItemRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? description,
    Expression<int>? priority,
    Expression<int>? isMandatory,
    Expression<String>? dueDay,
    Expression<String>? startDay,
    Expression<String>? archivedDay,
    Expression<String>? deletedDay,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? line,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority,
      if (isMandatory != null) 'is_mandatory': isMandatory,
      if (dueDay != null) 'due_day': dueDay,
      if (startDay != null) 'start_day': startDay,
      if (archivedDay != null) 'archived_day': archivedDay,
      if (deletedDay != null) 'deleted_day': deletedDay,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (line != null) 'line': line,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? title,
    Value<String>? description,
    Value<int>? priority,
    Value<int>? isMandatory,
    Value<String?>? dueDay,
    Value<String>? startDay,
    Value<String?>? archivedDay,
    Value<String?>? deletedDay,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? line,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isMandatory: isMandatory ?? this.isMandatory,
      dueDay: dueDay ?? this.dueDay,
      startDay: startDay ?? this.startDay,
      archivedDay: archivedDay ?? this.archivedDay,
      deletedDay: deletedDay ?? this.deletedDay,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      line: line ?? this.line,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (isMandatory.present) {
      map['is_mandatory'] = Variable<int>(isMandatory.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<String>(dueDay.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<String>(startDay.value);
    }
    if (archivedDay.present) {
      map['archived_day'] = Variable<String>(archivedDay.value);
    }
    if (deletedDay.present) {
      map['deleted_day'] = Variable<String>(deletedDay.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (line.present) {
      map['line'] = Variable<int>(line.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('isMandatory: $isMandatory, ')
          ..write('dueDay: $dueDay, ')
          ..write('startDay: $startDay, ')
          ..write('archivedDay: $archivedDay, ')
          ..write('deletedDay: $deletedDay, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('line: $line, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Completions extends Table with TableInfo<Completions, CompletionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Completions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES items(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (day GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, day, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompletionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, day};
  @override
  CompletionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompletionRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      )!,
    );
  }

  @override
  Completions createAlias(String alias) {
    return Completions(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY(item_id, day)'];
  @override
  bool get dontWriteConstraints => true;
}

class CompletionRow extends DataClass implements Insertable<CompletionRow> {
  final String itemId;
  final String day;
  final int completedAt;
  const CompletionRow({
    required this.itemId,
    required this.day,
    required this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['day'] = Variable<String>(day);
    map['completed_at'] = Variable<int>(completedAt);
    return map;
  }

  CompletionsCompanion toCompanion(bool nullToAbsent) {
    return CompletionsCompanion(
      itemId: Value(itemId),
      day: Value(day),
      completedAt: Value(completedAt),
    );
  }

  factory CompletionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompletionRow(
      itemId: serializer.fromJson<String>(json['item_id']),
      day: serializer.fromJson<String>(json['day']),
      completedAt: serializer.fromJson<int>(json['completed_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'item_id': serializer.toJson<String>(itemId),
      'day': serializer.toJson<String>(day),
      'completed_at': serializer.toJson<int>(completedAt),
    };
  }

  CompletionRow copyWith({String? itemId, String? day, int? completedAt}) =>
      CompletionRow(
        itemId: itemId ?? this.itemId,
        day: day ?? this.day,
        completedAt: completedAt ?? this.completedAt,
      );
  CompletionRow copyWithCompanion(CompletionsCompanion data) {
    return CompletionRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      day: data.day.present ? data.day.value : this.day,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompletionRow(')
          ..write('itemId: $itemId, ')
          ..write('day: $day, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, day, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompletionRow &&
          other.itemId == this.itemId &&
          other.day == this.day &&
          other.completedAt == this.completedAt);
}

class CompletionsCompanion extends UpdateCompanion<CompletionRow> {
  final Value<String> itemId;
  final Value<String> day;
  final Value<int> completedAt;
  const CompletionsCompanion({
    this.itemId = const Value.absent(),
    this.day = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  CompletionsCompanion.insert({
    required String itemId,
    required String day,
    required int completedAt,
  }) : itemId = Value(itemId),
       day = Value(day),
       completedAt = Value(completedAt);
  static Insertable<CompletionRow> custom({
    Expression<String>? itemId,
    Expression<String>? day,
    Expression<int>? completedAt,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (day != null) 'day': day,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  CompletionsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? day,
    Value<int>? completedAt,
  }) {
    return CompletionsCompanion(
      itemId: itemId ?? this.itemId,
      day: day ?? this.day,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompletionsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('day: $day, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class ItemMoves extends Table with TableInfo<ItemMoves, ItemMoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ItemMoves(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES items(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (day GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'missed\', \'postponed\'))',
  );
  static const VerificationMeta _movedToMeta = const VerificationMeta(
    'movedTo',
  );
  late final GeneratedColumn<String> movedTo = GeneratedColumn<String>(
    'moved_to',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (moved_to > day)',
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, day, kind, movedTo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemMoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('moved_to')) {
      context.handle(
        _movedToMeta,
        movedTo.isAcceptableOrUnknown(data['moved_to']!, _movedToMeta),
      );
    } else if (isInserting) {
      context.missing(_movedToMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, day};
  @override
  ItemMoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemMoveRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      movedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moved_to'],
      )!,
    );
  }

  @override
  ItemMoves createAlias(String alias) {
    return ItemMoves(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY(item_id, day)'];
  @override
  bool get dontWriteConstraints => true;
}

class ItemMoveRow extends DataClass implements Insertable<ItemMoveRow> {
  final String itemId;
  final String day;
  final String kind;
  final String movedTo;
  const ItemMoveRow({
    required this.itemId,
    required this.day,
    required this.kind,
    required this.movedTo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['day'] = Variable<String>(day);
    map['kind'] = Variable<String>(kind);
    map['moved_to'] = Variable<String>(movedTo);
    return map;
  }

  ItemMovesCompanion toCompanion(bool nullToAbsent) {
    return ItemMovesCompanion(
      itemId: Value(itemId),
      day: Value(day),
      kind: Value(kind),
      movedTo: Value(movedTo),
    );
  }

  factory ItemMoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemMoveRow(
      itemId: serializer.fromJson<String>(json['item_id']),
      day: serializer.fromJson<String>(json['day']),
      kind: serializer.fromJson<String>(json['kind']),
      movedTo: serializer.fromJson<String>(json['moved_to']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'item_id': serializer.toJson<String>(itemId),
      'day': serializer.toJson<String>(day),
      'kind': serializer.toJson<String>(kind),
      'moved_to': serializer.toJson<String>(movedTo),
    };
  }

  ItemMoveRow copyWith({
    String? itemId,
    String? day,
    String? kind,
    String? movedTo,
  }) => ItemMoveRow(
    itemId: itemId ?? this.itemId,
    day: day ?? this.day,
    kind: kind ?? this.kind,
    movedTo: movedTo ?? this.movedTo,
  );
  ItemMoveRow copyWithCompanion(ItemMovesCompanion data) {
    return ItemMoveRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      day: data.day.present ? data.day.value : this.day,
      kind: data.kind.present ? data.kind.value : this.kind,
      movedTo: data.movedTo.present ? data.movedTo.value : this.movedTo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemMoveRow(')
          ..write('itemId: $itemId, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('movedTo: $movedTo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, day, kind, movedTo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemMoveRow &&
          other.itemId == this.itemId &&
          other.day == this.day &&
          other.kind == this.kind &&
          other.movedTo == this.movedTo);
}

class ItemMovesCompanion extends UpdateCompanion<ItemMoveRow> {
  final Value<String> itemId;
  final Value<String> day;
  final Value<String> kind;
  final Value<String> movedTo;
  const ItemMovesCompanion({
    this.itemId = const Value.absent(),
    this.day = const Value.absent(),
    this.kind = const Value.absent(),
    this.movedTo = const Value.absent(),
  });
  ItemMovesCompanion.insert({
    required String itemId,
    required String day,
    required String kind,
    required String movedTo,
  }) : itemId = Value(itemId),
       day = Value(day),
       kind = Value(kind),
       movedTo = Value(movedTo);
  static Insertable<ItemMoveRow> custom({
    Expression<String>? itemId,
    Expression<String>? day,
    Expression<String>? kind,
    Expression<String>? movedTo,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (day != null) 'day': day,
      if (kind != null) 'kind': kind,
      if (movedTo != null) 'moved_to': movedTo,
    });
  }

  ItemMovesCompanion copyWith({
    Value<String>? itemId,
    Value<String>? day,
    Value<String>? kind,
    Value<String>? movedTo,
  }) {
    return ItemMovesCompanion(
      itemId: itemId ?? this.itemId,
      day: day ?? this.day,
      kind: kind ?? this.kind,
      movedTo: movedTo ?? this.movedTo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (movedTo.present) {
      map['moved_to'] = Variable<String>(movedTo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemMovesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('movedTo: $movedTo')
          ..write(')'))
        .toString();
  }
}

class HabitTargets extends Table with TableInfo<HabitTargets, HabitTargetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  HabitTargets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES items(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _fromWeekMeta = const VerificationMeta(
    'fromWeek',
  );
  late final GeneratedColumn<String> fromWeek = GeneratedColumn<String>(
    'from_week',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (strftime(\'%w\', from_week) = \'1\')',
  );
  static const VerificationMeta _weeklyTargetMeta = const VerificationMeta(
    'weeklyTarget',
  );
  late final GeneratedColumn<int> weeklyTarget = GeneratedColumn<int>(
    'weekly_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (weekly_target BETWEEN 1 AND 7)',
  );
  @override
  List<GeneratedColumn> get $columns => [habitId, fromWeek, weeklyTarget];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitTargetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('from_week')) {
      context.handle(
        _fromWeekMeta,
        fromWeek.isAcceptableOrUnknown(data['from_week']!, _fromWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_fromWeekMeta);
    }
    if (data.containsKey('weekly_target')) {
      context.handle(
        _weeklyTargetMeta,
        weeklyTarget.isAcceptableOrUnknown(
          data['weekly_target']!,
          _weeklyTargetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weeklyTargetMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId, fromWeek};
  @override
  HabitTargetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitTargetRow(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      fromWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_week'],
      )!,
      weeklyTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_target'],
      )!,
    );
  }

  @override
  HabitTargets createAlias(String alias) {
    return HabitTargets(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(habit_id, from_week)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class HabitTargetRow extends DataClass implements Insertable<HabitTargetRow> {
  final String habitId;
  final String fromWeek;
  final int weeklyTarget;
  const HabitTargetRow({
    required this.habitId,
    required this.fromWeek,
    required this.weeklyTarget,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<String>(habitId);
    map['from_week'] = Variable<String>(fromWeek);
    map['weekly_target'] = Variable<int>(weeklyTarget);
    return map;
  }

  HabitTargetsCompanion toCompanion(bool nullToAbsent) {
    return HabitTargetsCompanion(
      habitId: Value(habitId),
      fromWeek: Value(fromWeek),
      weeklyTarget: Value(weeklyTarget),
    );
  }

  factory HabitTargetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitTargetRow(
      habitId: serializer.fromJson<String>(json['habit_id']),
      fromWeek: serializer.fromJson<String>(json['from_week']),
      weeklyTarget: serializer.fromJson<int>(json['weekly_target']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habit_id': serializer.toJson<String>(habitId),
      'from_week': serializer.toJson<String>(fromWeek),
      'weekly_target': serializer.toJson<int>(weeklyTarget),
    };
  }

  HabitTargetRow copyWith({
    String? habitId,
    String? fromWeek,
    int? weeklyTarget,
  }) => HabitTargetRow(
    habitId: habitId ?? this.habitId,
    fromWeek: fromWeek ?? this.fromWeek,
    weeklyTarget: weeklyTarget ?? this.weeklyTarget,
  );
  HabitTargetRow copyWithCompanion(HabitTargetsCompanion data) {
    return HabitTargetRow(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      fromWeek: data.fromWeek.present ? data.fromWeek.value : this.fromWeek,
      weeklyTarget: data.weeklyTarget.present
          ? data.weeklyTarget.value
          : this.weeklyTarget,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitTargetRow(')
          ..write('habitId: $habitId, ')
          ..write('fromWeek: $fromWeek, ')
          ..write('weeklyTarget: $weeklyTarget')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(habitId, fromWeek, weeklyTarget);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitTargetRow &&
          other.habitId == this.habitId &&
          other.fromWeek == this.fromWeek &&
          other.weeklyTarget == this.weeklyTarget);
}

class HabitTargetsCompanion extends UpdateCompanion<HabitTargetRow> {
  final Value<String> habitId;
  final Value<String> fromWeek;
  final Value<int> weeklyTarget;
  const HabitTargetsCompanion({
    this.habitId = const Value.absent(),
    this.fromWeek = const Value.absent(),
    this.weeklyTarget = const Value.absent(),
  });
  HabitTargetsCompanion.insert({
    required String habitId,
    required String fromWeek,
    required int weeklyTarget,
  }) : habitId = Value(habitId),
       fromWeek = Value(fromWeek),
       weeklyTarget = Value(weeklyTarget);
  static Insertable<HabitTargetRow> custom({
    Expression<String>? habitId,
    Expression<String>? fromWeek,
    Expression<int>? weeklyTarget,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (fromWeek != null) 'from_week': fromWeek,
      if (weeklyTarget != null) 'weekly_target': weeklyTarget,
    });
  }

  HabitTargetsCompanion copyWith({
    Value<String>? habitId,
    Value<String>? fromWeek,
    Value<int>? weeklyTarget,
  }) {
    return HabitTargetsCompanion(
      habitId: habitId ?? this.habitId,
      fromWeek: fromWeek ?? this.fromWeek,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (fromWeek.present) {
      map['from_week'] = Variable<String>(fromWeek.value);
    }
    if (weeklyTarget.present) {
      map['weekly_target'] = Variable<int>(weeklyTarget.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitTargetsCompanion(')
          ..write('habitId: $habitId, ')
          ..write('fromWeek: $fromWeek, ')
          ..write('weeklyTarget: $weeklyTarget')
          ..write(')'))
        .toString();
  }
}

class DayNotes extends Table with TableInfo<DayNotes, DayNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DayNotes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY CHECK (day GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(content)) > 0)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [day, content, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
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
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DayNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayNoteRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  DayNotes createAlias(String alias) {
    return DayNotes(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class DayNoteRow extends DataClass implements Insertable<DayNoteRow> {
  final String day;
  final String content;
  final int createdAt;
  final int updatedAt;
  const DayNoteRow({
    required this.day,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DayNotesCompanion toCompanion(bool nullToAbsent) {
    return DayNotesCompanion(
      day: Value(day),
      content: Value(content),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DayNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayNoteRow(
      day: serializer.fromJson<String>(json['day']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'content': serializer.toJson<String>(content),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  DayNoteRow copyWith({
    String? day,
    String? content,
    int? createdAt,
    int? updatedAt,
  }) => DayNoteRow(
    day: day ?? this.day,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DayNoteRow copyWithCompanion(DayNotesCompanion data) {
    return DayNoteRow(
      day: data.day.present ? data.day.value : this.day,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayNoteRow(')
          ..write('day: $day, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, content, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayNoteRow &&
          other.day == this.day &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DayNotesCompanion extends UpdateCompanion<DayNoteRow> {
  final Value<String> day;
  final Value<String> content;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DayNotesCompanion({
    this.day = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayNotesCompanion.insert({
    required String day,
    required String content,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       content = Value(content),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DayNoteRow> custom({
    Expression<String>? day,
    Expression<String>? content,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayNotesCompanion copyWith({
    Value<String>? day,
    Value<String>? content,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DayNotesCompanion(
      day: day ?? this.day,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayNotesCompanion(')
          ..write('day: $day, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  late final Items items = Items(this);
  late final Index idxItemsDue = Index(
    'idx_items_due',
    'CREATE INDEX idx_items_due ON items (due_day)',
  );
  late final Completions completions = Completions(this);
  late final Index idxCompletionsDay = Index(
    'idx_completions_day',
    'CREATE INDEX idx_completions_day ON completions (day)',
  );
  late final ItemMoves itemMoves = ItemMoves(this);
  late final Index idxItemMovesDay = Index(
    'idx_item_moves_day',
    'CREATE INDEX idx_item_moves_day ON item_moves (day)',
  );
  late final HabitTargets habitTargets = HabitTargets(this);
  late final DayNotes dayNotes = DayNotes(this);
  late final Trigger trgCompletionSingleInsert = Trigger(
    'CREATE TRIGGER trg_completion_single_insert BEFORE INSERT ON completions WHEN (SELECT type FROM items WHERE id = NEW.item_id) <> \'habit\' AND EXISTS (SELECT 1 FROM completions WHERE item_id = NEW.item_id) BEGIN SELECT RAISE (ABORT, \'task/goal already completed\');END',
    'trg_completion_single_insert',
  );
  late final Trigger trgCompletionSingleUpdate = Trigger(
    'CREATE TRIGGER trg_completion_single_update BEFORE UPDATE ON completions WHEN (SELECT type FROM items WHERE id = NEW.item_id) <> \'habit\' AND EXISTS (SELECT 1 FROM completions WHERE item_id = NEW.item_id AND NOT(item_id = OLD.item_id AND day = OLD.day)) BEGIN SELECT RAISE (ABORT, \'task/goal already completed\');END',
    'trg_completion_single_update',
  );
  late final Trigger trgItemTypeHistory = Trigger(
    'CREATE TRIGGER trg_item_type_history BEFORE UPDATE OF type ON items WHEN(OLD.type = \'habit\')<>(NEW.type = \'habit\')AND(EXISTS (SELECT 1 FROM completions WHERE item_id = OLD.id) OR EXISTS (SELECT 1 FROM item_moves WHERE item_id = OLD.id) OR EXISTS (SELECT 1 FROM habit_targets WHERE habit_id = OLD.id))BEGIN SELECT RAISE (ABORT, \'item has history\');END',
    'trg_item_type_history',
  );
  late final Trigger trgItemDueLocked = Trigger(
    'CREATE TRIGGER trg_item_due_locked BEFORE UPDATE OF due_day ON items WHEN OLD.due_day IS NOT NEW.due_day AND EXISTS (SELECT 1 FROM completions WHERE item_id = OLD.id) BEGIN SELECT RAISE (ABORT, \'completed item date is locked\');END',
    'trg_item_due_locked',
  );
  late final Trigger trgMoveType = Trigger(
    'CREATE TRIGGER trg_move_type BEFORE INSERT ON item_moves WHEN (SELECT type FROM items WHERE id = NEW.item_id) = \'habit\' BEGIN SELECT RAISE (ABORT, \'habit cannot be moved\');END',
    'trg_move_type',
  );
  late final Trigger trgTargetType = Trigger(
    'CREATE TRIGGER trg_target_type BEFORE INSERT ON habit_targets WHEN (SELECT type FROM items WHERE id = NEW.habit_id) <> \'habit\' BEGIN SELECT RAISE (ABORT, \'weekly target needs a habit\');END',
    'trg_target_type',
  );
  Selectable<PlansInRangeResult> plansInRange(
    String? from,
    String to,
    bool withOpen,
  ) {
    return customSelect(
      'SELECT"i"."id" AS "nested_0.id", "i"."type" AS "nested_0.type", "i"."title" AS "nested_0.title", "i"."description" AS "nested_0.description", "i"."priority" AS "nested_0.priority", "i"."is_mandatory" AS "nested_0.is_mandatory", "i"."due_day" AS "nested_0.due_day", "i"."start_day" AS "nested_0.start_day", "i"."archived_day" AS "nested_0.archived_day", "i"."deleted_day" AS "nested_0.deleted_day", "i"."created_at" AS "nested_0.created_at", "i"."updated_at" AS "nested_0.updated_at", "i"."line" AS "nested_0.line", c.day AS completed_day FROM items AS i LEFT JOIN completions AS c ON c.item_id = i.id WHERE i.type <> \'habit\' AND(i.deleted_day IS NULL OR i.deleted_day > ?1)AND(i.due_day BETWEEN ?1 AND ?2 OR c.day BETWEEN ?1 AND ?2 OR EXISTS (SELECT 1 AS _c0 FROM item_moves AS m WHERE m.item_id = i.id AND m.day BETWEEN ?1 AND ?2) OR(?3 AND c.day IS NULL AND(i.type = \'goal\' OR i.due_day < ?1)))',
      variables: [
        Variable<String>(from),
        Variable<String>(to),
        Variable<bool>(withOpen),
      ],
      readsFrom: {completions, items, itemMoves},
    ).asyncMap(
      (QueryRow row) async => PlansInRangeResult(
        i: await items.mapFromRow(row, tablePrefix: 'nested_0'),
        completedDay: row.readNullable<String>('completed_day'),
      ),
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    items,
    idxItemsDue,
    completions,
    idxCompletionsDay,
    itemMoves,
    idxItemMovesDay,
    habitTargets,
    dayNotes,
    trgCompletionSingleInsert,
    trgCompletionSingleUpdate,
    trgItemTypeHistory,
    trgItemDueLocked,
    trgMoveType,
    trgTargetType,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('completions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('item_moves', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_targets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'completions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'completions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'item_moves',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habit_targets',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
  ]);
}

class PlansInRangeResult {
  final ItemRow i;
  final String? completedDay;
  PlansInRangeResult({required this.i, this.completedDay});
}
