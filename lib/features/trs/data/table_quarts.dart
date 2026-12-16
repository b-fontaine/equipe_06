// Définition drift de la table `quarts` : un quart d'un poste, borné par deux instants UTC.
// Une contrainte CHECK cite sa propre colonne : c'est l'écriture prévue par drift.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import 'table_postes.dart';

@DataClassName('QuartLigne')
class Quarts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get posteId => integer().references(Postes, #id)();
  DateTimeColumn get debutUtc => dateTime()();
  DateTimeColumn get finUtc =>
      dateTime().check(finUtc.isBiggerThan(debutUtc))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {posteId, debutUtc},
  ];
}
