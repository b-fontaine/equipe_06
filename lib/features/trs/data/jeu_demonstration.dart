// Enregistre le jeu de démonstration fictif dans la base : la campagne de
// `campagne_fictive.dart`, et les machines, modèles, temps par machine et composants de
// docs/usine_fictive.md.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/declaration.dart';
import 'campagne_fictive.dart';
import 'table_arrets.dart';

/// Composants par modèle (CT-12, CT-15, CT-20), descriptions fictives.
const _composants = [
  ('Carte de commande', ['1 (commune)', '1 (commune)', '1 (commune)']),
  (
    'Élément sensible (thermistance)',
    [
      'CTN standard, plage 120 °C',
      'CTN haute température, plage 150 °C',
      'CTN haute température, plage 200 °C',
    ],
  ),
  ('Boîtier', ['ABS', 'polyamide renforcé', 'polymère haute température']),
  ('Connecteur', ['standard 120 °C', '150 °C', '200 °C']),
  ('Joint d\'étanchéité', ['élastomère standard', 'silicone', 'fluoré (PTFE)']),
  (
    'Pâte à braser',
    [
      'standard (SAC305)',
      'standard (SAC305), profil plus long',
      'à haute tenue thermique',
    ],
  ),
  ('Vis de fixation', ['inox', 'inox', 'inox renforcé']),
  ('Étiquette de modèle', ['1', '1', '1']),
];

/// Charge le jeu dans une base vide.
Future<void> chargerJeuDemonstration(BaseDeDonnees base) {
  final campagne = campagneFictive();
  return base.batch((lot) {
    lot.insertAll(base.modeles, [
      for (final (i, m) in modelesLigne4.indexed)
        ModelesCompanion.insert(
          id: Value(i + 1),
          code: m.code,
          plageMaxC: m.plageMaxC,
        ),
    ]);
    lot.insertAll(base.ordresFabrication, [
      for (final o in campagne.ordres)
        OrdresFabricationCompanion.insert(
          id: Value(o.id),
          numeroOf: o.numero,
          produit: o.produit,
          quantiteLancee: o.quantiteLancee,
          tempsCycleIdealS: o.tempsCycleIdealS,
        ),
    ]);
    lot.insertAll(base.postes, [
      for (final p in campagne.postes)
        PostesCompanion.insert(
          id: Value(p.id),
          code: p.code,
          nom: p.nom,
          ligne: 4,
        ),
    ]);
    // Un poste, une machine : même identifiant.
    lot.insertAll(base.machines, [
      for (final p in campagne.postes)
        MachinesCompanion.insert(id: Value(p.id), poste: p.id, nom: p.machine),
    ]);
    lot.insertAll(base.tempsCycleMachines, [
      for (final (i, m) in modelesLigne4.indexed)
        for (final (j, tempsS) in m.tempsCycleS.indexed)
          TempsCycleMachinesCompanion.insert(
            modele: i + 1,
            machine: j + 1,
            tempsCycleS: tempsS,
          ),
    ]);
    lot.insertAll(base.composantsModele, [
      for (final (nom, descriptions) in _composants)
        for (final (i, description) in descriptions.indexed)
          ComposantsModeleCompanion.insert(
            modele: i + 1,
            composant: nom,
            description: description,
          ),
    ]);
    lot.insertAll(base.quarts, [
      for (final f in campagne.fiches)
        QuartsCompanion.insert(
          id: Value(f.id),
          poste: f.posteId,
          debutUtc: f.quart.debutUtc,
          finUtc: f.quart.finUtc,
        ),
    ]);
    lot.insertAll(base.arrets, [
      for (final f in campagne.fiches)
        for (final a in f.arrets) ligneArret(f.id, a),
    ]);
    lot.insertAll(base.declarationsProduction, [
      for (final f in campagne.fiches)
        for (final d in f.declarations) ligneDeclaration(f.id, d),
    ]);
  });
}

ArretsCompanion ligneArret(int quartId, Arret a) => ArretsCompanion.insert(
  id: Value.absentIfNull(a.id),
  quart: quartId,
  debutUtc: a.debutUtc.toUtc(),
  finUtc: a.finUtc.toUtc(),
  categorie: categoriesArret[a.categorie.index],
  commentaire: Value(a.commentaire.isEmpty ? null : a.commentaire),
  ticketGmao: Value(a.ticketGmao),
);

DeclarationsProductionCompanion ligneDeclaration(int quartId, Declaration d) =>
    DeclarationsProductionCompanion.insert(
      quart: quartId,
      ordreFabrication: d.ordreId!,
      piecesProduites: d.piecesProduites,
      piecesRebutees: d.piecesRebutees,
    );
