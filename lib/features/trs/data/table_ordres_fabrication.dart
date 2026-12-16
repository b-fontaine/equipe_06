// Table `ordre_fabrication` (OF) : un produit à fabriquer, avec son temps de cycle idéal en secondes.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

@DataClassName('OrdreFabricationLigne')
class OrdresFabrication extends Table {
  @override
  String get tableName => 'ordre_fabrication';

  IntColumn get id => integer().autoIncrement()();

  TextColumn get numeroOf => text().unique()();

  TextColumn get produit => text()();

  IntColumn get quantiteLancee =>
      integer().check(quantiteLancee.isBiggerOrEqualValue(1))();

  /// Temps de cycle idéal, en secondes (suffixe `S`), issu de la gamme.
  IntColumn get tempsCycleIdealS =>
      integer().check(tempsCycleIdealS.isBiggerOrEqualValue(1))();
}
