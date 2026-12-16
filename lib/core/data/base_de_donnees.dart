// Base SQLite de l'application (drift) : liste des tables, version du schéma et migrations.
import 'package:drift/drift.dart';

import '../../features/jets/data/table_jets.dart';
import '../../features/trs/data/table_arrets.dart';
import '../../features/trs/data/table_declarations_production.dart';
import '../../features/trs/data/table_machines.dart';
import '../../features/trs/data/table_modeles.dart';
import '../../features/trs/data/table_ordres_fabrication.dart';
import '../../features/trs/data/table_postes.dart';
import '../../features/trs/data/table_quarts.dart';
import 'base_de_donnees.steps.dart';
import 'connexion.dart';

part 'base_de_donnees.g.dart';

@DriftDatabase(
  tables: [
    Jets,
    Postes,
    Quarts,
    OrdresFabrication,
    DeclarationsProduction,
    Arrets,
    Machines,
    Modeles,
    TempsCycleMachines,
    ComposantsModele,
  ],
)
class BaseDeDonnees extends _$BaseDeDonnees {
  /// Ouvre la base persistante de l'application, ou celle fournie (base en mémoire des tests).
  BaseDeDonnees([QueryExecutor? executor])
    : super(executor ?? ouvrirConnexion());

  /// À augmenter de 1 à chaque changement du schéma (voir docs/ARCHITECTURE.md, section 7).
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // Version 2 : tables du thème B. L'exemple jets est gardé (décision d'équipe en attente).
      from1To2: (m, schema) async {
        await m.createTable(schema.poste);
        await m.createTable(schema.quart);
        await m.createTable(schema.ordreFabrication);
        await m.createTable(schema.declarationProduction);
        await m.createTable(schema.arret);
      },
      // Version 3 : machines, modèles, temps par machine et composants (docs/usine_fictive.md).
      from2To3: (m, schema) async {
        await m.createTable(schema.machine);
        await m.createTable(schema.modele);
        await m.createTable(schema.tempsCycleMachine);
        await m.createTable(schema.composantModele);
      },
    ),
    beforeOpen: (details) async {
      // SQLite n'applique les clés étrangères que si on le lui demande, à chaque ouverture.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
