import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../environment/app_environment.dart';

part 'app_database.g.dart';

/// Single-row table of settings that belong to this device.
@DataClassName('LocalStateRow')
class LocalState extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();

  TextColumn get theme => text().withDefault(const Constant('system'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local SQLite database.
///
/// Later milestones add the catalogue cache and quotation drafts. Migrations
/// may rebuild caches, but must never drop draft tables: drafts can hold work
/// that has not reached the server.
@DriftDatabase(tables: [LocalState])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.open(AppEnvironment environment)
    : super(driftDatabase(name: environment.databaseName));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Opens the database if needed and runs a trivial query.
  Future<void> verify() async {
    await customSelect('SELECT 1').get();
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.open(ref.watch(appEnvironmentProvider));
  ref.onDispose(database.close);
  return database;
});

final databaseReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(appDatabaseProvider).verify(),
);
