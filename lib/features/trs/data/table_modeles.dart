// Tables `modele`, `temps_cycle_machine` et `composant_modele` (docs/usine_fictive.md).
// Les temps de cycle sont en secondes (suffixe `S`) ; le goulot d'un modèle est le plus long.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import 'table_machines.dart';

@DataClassName('ModeleLigne')
class Modeles extends Table {
  @override
  String get tableName => 'modele';

  IntColumn get id => integer().autoIncrement()();

  /// Code du capteur, unique (ex. « CT-12 »).
  TextColumn get code => text().unique()();

  /// Plage de mesure maximale, en °C.
  IntColumn get plageMaxC => integer().check(plageMaxC.isBiggerThanValue(0))();
}

@DataClassName('TempsCycleMachineLigne')
class TempsCycleMachines extends Table {
  @override
  String get tableName => 'temps_cycle_machine';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get modele => integer().references(Modeles, #id)();

  IntColumn get machine => integer().references(Machines, #id)();

  /// Secondes par pièce sur cette machine, pour ce modèle.
  IntColumn get tempsCycleS =>
      integer().check(tempsCycleS.isBiggerOrEqualValue(1))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {modele, machine},
  ];
}

@DataClassName('ComposantModeleLigne')
class ComposantsModele extends Table {
  @override
  String get tableName => 'composant_modele';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get modele => integer().references(Modeles, #id)();

  TextColumn get composant => text()();

  /// Description fictive, par modèle (pas de référence de fournisseur réel).
  TextColumn get description => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {modele, composant},
  ];
}
