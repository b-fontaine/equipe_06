// Table `arret` : un arrêt pendant un quart. Horodatages en UTC.
// Aucun identifiant d'opérateur, et le commentaire ne doit contenir aucun nom (mesure de conformité).
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import 'table_quarts.dart';

/// Catégories de l'énoncé : les trois premières sont planifiées.
const categoriesArret = [
  'pause',
  'maintenance_preventive',
  'etalonnage',
  'panne',
  'changement_serie',
  'attente_matiere',
  'micro_arret',
];

@DataClassName('ArretLigne')
class Arrets extends Table {
  @override
  String get tableName => 'arret';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get quart => integer().references(Quarts, #id)();

  DateTimeColumn get debutUtc => dateTime()();

  DateTimeColumn get finUtc => dateTime()();

  TextColumn get categorie => text().check(categorie.isIn(categoriesArret))();

  TextColumn get commentaire => text().nullable()();

  TextColumn get ticketGmao => text().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (fin_utc > debut_utc)'];
}
