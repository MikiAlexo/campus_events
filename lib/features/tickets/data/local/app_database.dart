import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Stored RSVP registrations.
@DataClassName('RegistrationRow')
class Registrations extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get eventId => text()();
  DateTimeColumn get registeredAt => dateTime()();
  TextColumn get status => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {userId, eventId},
  ];
}

/// Stored digital tickets issued for registrations.
@DataClassName('TicketRow')
class Tickets extends Table {
  TextColumn get id => text()();
  TextColumn get registrationId => text()();
  TextColumn get qrCodeValue => text().unique()();
  DateTimeColumn get issuedAt => dateTime()();
  TextColumn get status => text()();
  DateTimeColumn get checkedInAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local SQLite database for RSVPs, registrations, and digital tickets.
@DriftDatabase(tables: <Type>[Registrations, Tickets])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.e);

  /// In-memory database for tests.
  LocalDatabase.memory() : super(NativeDatabase.memory());

  /// Opens the on-device database file stored in the app documents folder.
  static LocalDatabase open() {
    return LocalDatabase(
      LazyDatabase(() async {
        final Directory directory = await getApplicationDocumentsDirectory();
        final File file = File(p.join(directory.path, 'campus_events.sqlite'));
        return NativeDatabase.createInBackground(file);
      }),
    );
  }

  @override
  int get schemaVersion => 1;
}
