// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RegistrationsTable extends Registrations
    with TableInfo<$RegistrationsTable, RegistrationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistrationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registeredAtMeta = const VerificationMeta(
    'registeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> registeredAt = GeneratedColumn<DateTime>(
    'registered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    eventId,
    registeredAt,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registrations';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegistrationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('registered_at')) {
      context.handle(
        _registeredAtMeta,
        registeredAt.isAcceptableOrUnknown(
          data['registered_at']!,
          _registeredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registeredAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userId, eventId},
  ];
  @override
  RegistrationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistrationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      registeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}registered_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $RegistrationsTable createAlias(String alias) {
    return $RegistrationsTable(attachedDatabase, alias);
  }
}

class RegistrationRow extends DataClass implements Insertable<RegistrationRow> {
  final String id;
  final String userId;
  final String eventId;
  final DateTime registeredAt;
  final String status;
  const RegistrationRow({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.registeredAt,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['event_id'] = Variable<String>(eventId);
    map['registered_at'] = Variable<DateTime>(registeredAt);
    map['status'] = Variable<String>(status);
    return map;
  }

  RegistrationsCompanion toCompanion(bool nullToAbsent) {
    return RegistrationsCompanion(
      id: Value(id),
      userId: Value(userId),
      eventId: Value(eventId),
      registeredAt: Value(registeredAt),
      status: Value(status),
    );
  }

  factory RegistrationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistrationRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      eventId: serializer.fromJson<String>(json['eventId']),
      registeredAt: serializer.fromJson<DateTime>(json['registeredAt']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'eventId': serializer.toJson<String>(eventId),
      'registeredAt': serializer.toJson<DateTime>(registeredAt),
      'status': serializer.toJson<String>(status),
    };
  }

  RegistrationRow copyWith({
    String? id,
    String? userId,
    String? eventId,
    DateTime? registeredAt,
    String? status,
  }) => RegistrationRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    eventId: eventId ?? this.eventId,
    registeredAt: registeredAt ?? this.registeredAt,
    status: status ?? this.status,
  );
  RegistrationRow copyWithCompanion(RegistrationsCompanion data) {
    return RegistrationRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      registeredAt: data.registeredAt.present
          ? data.registeredAt.value
          : this.registeredAt,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistrationRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('eventId: $eventId, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, eventId, registeredAt, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistrationRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.eventId == this.eventId &&
          other.registeredAt == this.registeredAt &&
          other.status == this.status);
}

class RegistrationsCompanion extends UpdateCompanion<RegistrationRow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> eventId;
  final Value<DateTime> registeredAt;
  final Value<String> status;
  final Value<int> rowid;
  const RegistrationsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.registeredAt = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RegistrationsCompanion.insert({
    required String id,
    required String userId,
    required String eventId,
    required DateTime registeredAt,
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       eventId = Value(eventId),
       registeredAt = Value(registeredAt),
       status = Value(status);
  static Insertable<RegistrationRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? eventId,
    Expression<DateTime>? registeredAt,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (eventId != null) 'event_id': eventId,
      if (registeredAt != null) 'registered_at': registeredAt,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RegistrationsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? eventId,
    Value<DateTime>? registeredAt,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return RegistrationsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      eventId: eventId ?? this.eventId,
      registeredAt: registeredAt ?? this.registeredAt,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (registeredAt.present) {
      map['registered_at'] = Variable<DateTime>(registeredAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistrationsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('eventId: $eventId, ')
          ..write('registeredAt: $registeredAt, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TicketsTable extends Tickets with TableInfo<$TicketsTable, TicketRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TicketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registrationIdMeta = const VerificationMeta(
    'registrationId',
  );
  @override
  late final GeneratedColumn<String> registrationId = GeneratedColumn<String>(
    'registration_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qrCodeValueMeta = const VerificationMeta(
    'qrCodeValue',
  );
  @override
  late final GeneratedColumn<String> qrCodeValue = GeneratedColumn<String>(
    'qr_code_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _issuedAtMeta = const VerificationMeta(
    'issuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> issuedAt = GeneratedColumn<DateTime>(
    'issued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedInAtMeta = const VerificationMeta(
    'checkedInAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkedInAt = GeneratedColumn<DateTime>(
    'checked_in_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    registrationId,
    qrCodeValue,
    issuedAt,
    status,
    checkedInAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tickets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TicketRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('registration_id')) {
      context.handle(
        _registrationIdMeta,
        registrationId.isAcceptableOrUnknown(
          data['registration_id']!,
          _registrationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registrationIdMeta);
    }
    if (data.containsKey('qr_code_value')) {
      context.handle(
        _qrCodeValueMeta,
        qrCodeValue.isAcceptableOrUnknown(
          data['qr_code_value']!,
          _qrCodeValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_qrCodeValueMeta);
    }
    if (data.containsKey('issued_at')) {
      context.handle(
        _issuedAtMeta,
        issuedAt.isAcceptableOrUnknown(data['issued_at']!, _issuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_issuedAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('checked_in_at')) {
      context.handle(
        _checkedInAtMeta,
        checkedInAt.isAcceptableOrUnknown(
          data['checked_in_at']!,
          _checkedInAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TicketRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TicketRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      registrationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registration_id'],
      )!,
      qrCodeValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qr_code_value'],
      )!,
      issuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}issued_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      checkedInAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_in_at'],
      ),
    );
  }

  @override
  $TicketsTable createAlias(String alias) {
    return $TicketsTable(attachedDatabase, alias);
  }
}

class TicketRow extends DataClass implements Insertable<TicketRow> {
  final String id;
  final String registrationId;
  final String qrCodeValue;
  final DateTime issuedAt;
  final String status;
  final DateTime? checkedInAt;
  const TicketRow({
    required this.id,
    required this.registrationId,
    required this.qrCodeValue,
    required this.issuedAt,
    required this.status,
    this.checkedInAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['registration_id'] = Variable<String>(registrationId);
    map['qr_code_value'] = Variable<String>(qrCodeValue);
    map['issued_at'] = Variable<DateTime>(issuedAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || checkedInAt != null) {
      map['checked_in_at'] = Variable<DateTime>(checkedInAt);
    }
    return map;
  }

  TicketsCompanion toCompanion(bool nullToAbsent) {
    return TicketsCompanion(
      id: Value(id),
      registrationId: Value(registrationId),
      qrCodeValue: Value(qrCodeValue),
      issuedAt: Value(issuedAt),
      status: Value(status),
      checkedInAt: checkedInAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkedInAt),
    );
  }

  factory TicketRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TicketRow(
      id: serializer.fromJson<String>(json['id']),
      registrationId: serializer.fromJson<String>(json['registrationId']),
      qrCodeValue: serializer.fromJson<String>(json['qrCodeValue']),
      issuedAt: serializer.fromJson<DateTime>(json['issuedAt']),
      status: serializer.fromJson<String>(json['status']),
      checkedInAt: serializer.fromJson<DateTime?>(json['checkedInAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'registrationId': serializer.toJson<String>(registrationId),
      'qrCodeValue': serializer.toJson<String>(qrCodeValue),
      'issuedAt': serializer.toJson<DateTime>(issuedAt),
      'status': serializer.toJson<String>(status),
      'checkedInAt': serializer.toJson<DateTime?>(checkedInAt),
    };
  }

  TicketRow copyWith({
    String? id,
    String? registrationId,
    String? qrCodeValue,
    DateTime? issuedAt,
    String? status,
    Value<DateTime?> checkedInAt = const Value.absent(),
  }) => TicketRow(
    id: id ?? this.id,
    registrationId: registrationId ?? this.registrationId,
    qrCodeValue: qrCodeValue ?? this.qrCodeValue,
    issuedAt: issuedAt ?? this.issuedAt,
    status: status ?? this.status,
    checkedInAt: checkedInAt.present ? checkedInAt.value : this.checkedInAt,
  );
  TicketRow copyWithCompanion(TicketsCompanion data) {
    return TicketRow(
      id: data.id.present ? data.id.value : this.id,
      registrationId: data.registrationId.present
          ? data.registrationId.value
          : this.registrationId,
      qrCodeValue: data.qrCodeValue.present
          ? data.qrCodeValue.value
          : this.qrCodeValue,
      issuedAt: data.issuedAt.present ? data.issuedAt.value : this.issuedAt,
      status: data.status.present ? data.status.value : this.status,
      checkedInAt: data.checkedInAt.present
          ? data.checkedInAt.value
          : this.checkedInAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TicketRow(')
          ..write('id: $id, ')
          ..write('registrationId: $registrationId, ')
          ..write('qrCodeValue: $qrCodeValue, ')
          ..write('issuedAt: $issuedAt, ')
          ..write('status: $status, ')
          ..write('checkedInAt: $checkedInAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    registrationId,
    qrCodeValue,
    issuedAt,
    status,
    checkedInAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TicketRow &&
          other.id == this.id &&
          other.registrationId == this.registrationId &&
          other.qrCodeValue == this.qrCodeValue &&
          other.issuedAt == this.issuedAt &&
          other.status == this.status &&
          other.checkedInAt == this.checkedInAt);
}

class TicketsCompanion extends UpdateCompanion<TicketRow> {
  final Value<String> id;
  final Value<String> registrationId;
  final Value<String> qrCodeValue;
  final Value<DateTime> issuedAt;
  final Value<String> status;
  final Value<DateTime?> checkedInAt;
  final Value<int> rowid;
  const TicketsCompanion({
    this.id = const Value.absent(),
    this.registrationId = const Value.absent(),
    this.qrCodeValue = const Value.absent(),
    this.issuedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.checkedInAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TicketsCompanion.insert({
    required String id,
    required String registrationId,
    required String qrCodeValue,
    required DateTime issuedAt,
    required String status,
    this.checkedInAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       registrationId = Value(registrationId),
       qrCodeValue = Value(qrCodeValue),
       issuedAt = Value(issuedAt),
       status = Value(status);
  static Insertable<TicketRow> custom({
    Expression<String>? id,
    Expression<String>? registrationId,
    Expression<String>? qrCodeValue,
    Expression<DateTime>? issuedAt,
    Expression<String>? status,
    Expression<DateTime>? checkedInAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (registrationId != null) 'registration_id': registrationId,
      if (qrCodeValue != null) 'qr_code_value': qrCodeValue,
      if (issuedAt != null) 'issued_at': issuedAt,
      if (status != null) 'status': status,
      if (checkedInAt != null) 'checked_in_at': checkedInAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TicketsCompanion copyWith({
    Value<String>? id,
    Value<String>? registrationId,
    Value<String>? qrCodeValue,
    Value<DateTime>? issuedAt,
    Value<String>? status,
    Value<DateTime?>? checkedInAt,
    Value<int>? rowid,
  }) {
    return TicketsCompanion(
      id: id ?? this.id,
      registrationId: registrationId ?? this.registrationId,
      qrCodeValue: qrCodeValue ?? this.qrCodeValue,
      issuedAt: issuedAt ?? this.issuedAt,
      status: status ?? this.status,
      checkedInAt: checkedInAt ?? this.checkedInAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (registrationId.present) {
      map['registration_id'] = Variable<String>(registrationId.value);
    }
    if (qrCodeValue.present) {
      map['qr_code_value'] = Variable<String>(qrCodeValue.value);
    }
    if (issuedAt.present) {
      map['issued_at'] = Variable<DateTime>(issuedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (checkedInAt.present) {
      map['checked_in_at'] = Variable<DateTime>(checkedInAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TicketsCompanion(')
          ..write('id: $id, ')
          ..write('registrationId: $registrationId, ')
          ..write('qrCodeValue: $qrCodeValue, ')
          ..write('issuedAt: $issuedAt, ')
          ..write('status: $status, ')
          ..write('checkedInAt: $checkedInAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $RegistrationsTable registrations = $RegistrationsTable(this);
  late final $TicketsTable tickets = $TicketsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [registrations, tickets];
}

typedef $$RegistrationsTableCreateCompanionBuilder =
    RegistrationsCompanion Function({
      required String id,
      required String userId,
      required String eventId,
      required DateTime registeredAt,
      required String status,
      Value<int> rowid,
    });
typedef $$RegistrationsTableUpdateCompanionBuilder =
    RegistrationsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> eventId,
      Value<DateTime> registeredAt,
      Value<String> status,
      Value<int> rowid,
    });

class $$RegistrationsTableFilterComposer
    extends Composer<_$LocalDatabase, $RegistrationsTable> {
  $$RegistrationsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RegistrationsTableOrderingComposer
    extends Composer<_$LocalDatabase, $RegistrationsTable> {
  $$RegistrationsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RegistrationsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $RegistrationsTable> {
  $$RegistrationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<DateTime> get registeredAt => $composableBuilder(
    column: $table.registeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$RegistrationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $RegistrationsTable,
          RegistrationRow,
          $$RegistrationsTableFilterComposer,
          $$RegistrationsTableOrderingComposer,
          $$RegistrationsTableAnnotationComposer,
          $$RegistrationsTableCreateCompanionBuilder,
          $$RegistrationsTableUpdateCompanionBuilder,
          (
            RegistrationRow,
            BaseReferences<
              _$LocalDatabase,
              $RegistrationsTable,
              RegistrationRow
            >,
          ),
          RegistrationRow,
          PrefetchHooks Function()
        > {
  $$RegistrationsTableTableManager(
    _$LocalDatabase db,
    $RegistrationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistrationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistrationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistrationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<DateTime> registeredAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegistrationsCompanion(
                id: id,
                userId: userId,
                eventId: eventId,
                registeredAt: registeredAt,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String eventId,
                required DateTime registeredAt,
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => RegistrationsCompanion.insert(
                id: id,
                userId: userId,
                eventId: eventId,
                registeredAt: registeredAt,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RegistrationsTable, RegistrationRow>(table),
                  BaseReferences<
                    _$LocalDatabase,
                    $RegistrationsTable,
                    RegistrationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RegistrationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $RegistrationsTable,
      RegistrationRow,
      $$RegistrationsTableFilterComposer,
      $$RegistrationsTableOrderingComposer,
      $$RegistrationsTableAnnotationComposer,
      $$RegistrationsTableCreateCompanionBuilder,
      $$RegistrationsTableUpdateCompanionBuilder,
      (
        RegistrationRow,
        BaseReferences<_$LocalDatabase, $RegistrationsTable, RegistrationRow>,
      ),
      RegistrationRow,
      PrefetchHooks Function()
    >;
typedef $$TicketsTableCreateCompanionBuilder = TicketsCompanion Function({
  required String id,
  required String registrationId,
  required String qrCodeValue,
  required DateTime issuedAt,
  required String status,
  Value<DateTime?> checkedInAt,
  Value<int> rowid,
});
typedef $$TicketsTableUpdateCompanionBuilder = TicketsCompanion Function({
  Value<String> id,
  Value<String> registrationId,
  Value<String> qrCodeValue,
  Value<DateTime> issuedAt,
  Value<String> status,
  Value<DateTime?> checkedInAt,
  Value<int> rowid,
});

class $$TicketsTableFilterComposer
    extends Composer<_$LocalDatabase, $TicketsTable> {
  $$TicketsTableFilterComposer({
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

  ColumnFilters<String> get registrationId => $composableBuilder(
    column: $table.registrationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qrCodeValue => $composableBuilder(
    column: $table.qrCodeValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get issuedAt => $composableBuilder(
    column: $table.issuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedInAt => $composableBuilder(
    column: $table.checkedInAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TicketsTableOrderingComposer
    extends Composer<_$LocalDatabase, $TicketsTable> {
  $$TicketsTableOrderingComposer({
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

  ColumnOrderings<String> get registrationId => $composableBuilder(
    column: $table.registrationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qrCodeValue => $composableBuilder(
    column: $table.qrCodeValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get issuedAt => $composableBuilder(
    column: $table.issuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedInAt => $composableBuilder(
    column: $table.checkedInAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TicketsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $TicketsTable> {
  $$TicketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get registrationId => $composableBuilder(
    column: $table.registrationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qrCodeValue => $composableBuilder(
    column: $table.qrCodeValue,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get issuedAt =>
      $composableBuilder(column: $table.issuedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get checkedInAt => $composableBuilder(
    column: $table.checkedInAt,
    builder: (column) => column,
  );
}

class $$TicketsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $TicketsTable,
          TicketRow,
          $$TicketsTableFilterComposer,
          $$TicketsTableOrderingComposer,
          $$TicketsTableAnnotationComposer,
          $$TicketsTableCreateCompanionBuilder,
          $$TicketsTableUpdateCompanionBuilder,
          (
            TicketRow,
            BaseReferences<_$LocalDatabase, $TicketsTable, TicketRow>,
          ),
          TicketRow,
          PrefetchHooks Function()
        > {
  $$TicketsTableTableManager(_$LocalDatabase db, $TicketsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TicketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TicketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TicketsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> registrationId = const Value.absent(),
                Value<String> qrCodeValue = const Value.absent(),
                Value<DateTime> issuedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> checkedInAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TicketsCompanion(
                id: id,
                registrationId: registrationId,
                qrCodeValue: qrCodeValue,
                issuedAt: issuedAt,
                status: status,
                checkedInAt: checkedInAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String registrationId,
                required String qrCodeValue,
                required DateTime issuedAt,
                required String status,
                Value<DateTime?> checkedInAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TicketsCompanion.insert(
                id: id,
                registrationId: registrationId,
                qrCodeValue: qrCodeValue,
                issuedAt: issuedAt,
                status: status,
                checkedInAt: checkedInAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TicketsTable, TicketRow>(table),
                  BaseReferences<_$LocalDatabase, $TicketsTable, TicketRow>(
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

typedef $$TicketsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $TicketsTable,
      TicketRow,
      $$TicketsTableFilterComposer,
      $$TicketsTableOrderingComposer,
      $$TicketsTableAnnotationComposer,
      $$TicketsTableCreateCompanionBuilder,
      $$TicketsTableUpdateCompanionBuilder,
      (TicketRow, BaseReferences<_$LocalDatabase, $TicketsTable, TicketRow>),
      TicketRow,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$RegistrationsTableTableManager get registrations =>
      $$RegistrationsTableTableManager(_db, _db.registrations);
  $$TicketsTableTableManager get tickets =>
      $$TicketsTableTableManager(_db, _db.tickets);
}
