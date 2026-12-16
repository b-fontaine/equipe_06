// Tables `machine` : une machine par poste de la ligne 4 (docs/usine_fictive.md).
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import 'table_postes.dart';

@DataClassName('MachineLigne')
class Machines extends Table {
  @override
  String get tableName => 'machine';

  IntColumn get id => integer().autoIncrement()();

  /// Poste qui porte la machine ; un poste, une machine.
  IntColumn get poste => integer().references(Postes, #id).unique()();

  TextColumn get nom => text()();
}
