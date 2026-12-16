// Définition drift de la table `arrets`. Aucune colonne n'identifie un opérateur.
// Une contrainte CHECK cite sa propre colonne : c'est l'écriture prévue par drift.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import '../domain/entities/arret.dart';
import 'table_quarts.dart';

@DataClassName('ArretLigne')
class Arrets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get quartId => integer().references(Quarts, #id)();
  DateTimeColumn get debutUtc => dateTime()();
  DateTimeColumn get finUtc =>
      dateTime().check(finUtc.isBiggerThan(debutUtc))();
  TextColumn get categorie => textEnum<CategorieArret>()();
  TextColumn get commentaire => text().withDefault(const Constant(''))();
  TextColumn get ticketGmao => text().nullable()();
}
