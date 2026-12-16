// Définition drift de la table `postes`.
import 'package:drift/drift.dart';

@DataClassName('PosteLigne')
class Postes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()();
  TextColumn get nom => text()();
  TextColumn get machine => text()();
  IntColumn get ligne => integer()();
}
