// Table `quart` : une période de travail d'un poste. Horodatages en UTC.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import 'table_postes.dart';

@DataClassName('QuartLigne')
class Quarts extends Table {
  @override
  String get tableName => 'quart';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get poste => integer().references(Postes, #id)();

  DateTimeColumn get debutUtc => dateTime()();

  DateTimeColumn get finUtc => dateTime()();

  @override
  List<String> get customConstraints => ['CHECK (fin_utc > debut_utc)'];
}
