// Définition drift de la table `declarations_production` : une ligne par quart et par OF.
// Une contrainte CHECK cite sa propre colonne : c'est l'écriture prévue par drift.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import 'table_ordres_fabrication.dart';
import 'table_quarts.dart';

@DataClassName('DeclarationLigne')
class DeclarationsProduction extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get quartId => integer().references(Quarts, #id)();
  IntColumn get ordreId => integer().references(OrdresFabrication, #id)();
  IntColumn get piecesProduites =>
      integer().check(piecesProduites.isBiggerOrEqualValue(0))();
  IntColumn get piecesRebutees => integer().check(
    piecesRebutees.isBiggerOrEqualValue(0) &
        piecesRebutees.isSmallerOrEqual(piecesProduites),
  )();

  @override
  List<Set<Column>> get uniqueKeys => [
    {quartId, ordreId},
  ];
}
