// Table `declaration_production` : pièces produites et rebutées d'un quart pour un OF.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import 'table_ordres_fabrication.dart';
import 'table_quarts.dart';

@DataClassName('DeclarationProductionLigne')
class DeclarationsProduction extends Table {
  @override
  String get tableName => 'declaration_production';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get quart => integer().references(Quarts, #id)();

  IntColumn get ordreFabrication =>
      integer().references(OrdresFabrication, #id)();

  IntColumn get piecesProduites =>
      integer().check(piecesProduites.isBiggerOrEqualValue(0))();

  IntColumn get piecesRebutees =>
      integer().check(piecesRebutees.isBiggerOrEqualValue(0))();

  /// Une seule déclaration par quart et par OF (motif d'import `declaration_en_double`).
  @override
  List<Set<Column>> get uniqueKeys => [
    {quart, ordreFabrication},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (pieces_rebutees <= pieces_produites)',
  ];
}
