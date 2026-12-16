// Définition drift de la table `ordres_fabrication` (OF).
// Une contrainte CHECK cite sa propre colonne : c'est l'écriture prévue par drift.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

@DataClassName('OrdreLigne')
class OrdresFabrication extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get numeroOf => text().unique()();
  TextColumn get produit => text()();
  IntColumn get quantiteLancee =>
      integer().check(quantiteLancee.isBiggerThanValue(0))();

  /// En secondes.
  IntColumn get tempsCycleIdealS =>
      integer().check(tempsCycleIdealS.isBiggerThanValue(0))();
}
