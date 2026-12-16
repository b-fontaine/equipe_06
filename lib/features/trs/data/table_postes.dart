// Table `poste` : une machine de la ligne (thème B).
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

@DataClassName('PosteLigne')
class Postes extends Table {
  @override
  String get tableName => 'poste';

  IntColumn get id => integer().autoIncrement()();

  /// Code court du poste, unique (ex. « P1 »).
  TextColumn get code => text().unique()();

  TextColumn get nom => text()();

  /// Numéro de la ligne de production (ex. 4).
  IntColumn get ligne => integer()();
}
