// Jeu de démonstration fictif, repris de docs/usine_fictive.md : la ligne 4, ses 6 postes et
// machines, les 3 modèles CT-12, CT-15 et CT-20, 90 quarts par poste. Données inventées ; la
// graine fixe rend le jeu identique à chaque chargement.
import 'dart:math';

import '../../../core/data/base_de_donnees.dart';
import 'table_arrets.dart';

const grainesDemonstration = 2026;

const _quartsParPoste = 90;
const _dureeQuart = Duration(hours: 8);

/// Le 24 octobre 2026 à 20:00 UTC, à l'index 71 : quart de nuit, 540 minutes.
const _indexQuartDeNuit = 71;
const _dureeQuartDeNuit = Duration(minutes: 540);

/// Postes 1 et 2 : changer de modèle y demande un changement de série.
const _postesAvecChangementDeModele = {1, 2};

/// Les 6 postes de la ligne 4, dans l'ordre de la gamme, avec leur machine.
const _postes = [
  ('Approvisionnement', 'P1', 'Magasin robotisé'),
  ('Brasage', 'P2', 'Îlot de brasage sélectif'),
  ('Contrôle visuel', 'P3', 'Station de vision'),
  ('Vissage', 'P4', 'Cobot de vissage'),
  ('Étalonnage et test', 'P5', 'Banc d\'étalonnage automatique'),
  ('Conditionnement', 'P6', 'Étiqueteuse et conditionneuse automatique'),
];

/// Les 3 modèles, avec leur plage de mesure en °C.
const _modeles = [('CT-12', 120), ('CT-15', 150), ('CT-20', 200)];

/// Temps de cycle par machine (secondes par pièce), dans l'ordre des postes, pour chaque modèle.
/// Le goulot de chaque modèle est le plus long : 25, 32 et 40 s.
const _tempsCycle = {
  'CT-12': [6, 22, 8, 14, 25, 10],
  'CT-15': [7, 26, 8, 14, 32, 10],
  'CT-20': [8, 30, 9, 15, 40, 10],
};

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
Future<void> chargerJeuDemonstration(BaseDeDonnees base) async {
  await base.transaction(() async {
    final rng = Random(grainesDemonstration);

    final modeleIds = <String, int>{};
    final ofs = <int>[];
    for (final (code, plageMaxC) in _modeles) {
      final modele = await base
          .into(base.modeles)
          .insertReturning(
            ModelesCompanion.insert(code: code, plageMaxC: plageMaxC),
          );
      modeleIds[code] = modele.id;
    }
    for (final (code, _) in _modeles) {
      final cycleS = _tempsCycle[code]!.reduce(max);
      final of = await base
          .into(base.ordresFabrication)
          .insertReturning(
            OrdresFabricationCompanion.insert(
              numeroOf: 'OF-$code',
              produit: 'Capteur $code',
              quantiteLancee: 5000,
              tempsCycleIdealS: cycleS,
            ),
          );
      ofs.add(of.id);
    }

    final postesIds = <int>[];
    final machinesIds = <int>[];
    for (final (nomPoste, code, nomMachine) in _postes) {
      final poste = await base
          .into(base.postes)
          .insertReturning(
            PostesCompanion.insert(code: code, nom: nomPoste, ligne: 4),
          );
      final machine = await base
          .into(base.machines)
          .insertReturning(
            MachinesCompanion.insert(poste: poste.id, nom: nomMachine),
          );
      postesIds.add(poste.id);
      machinesIds.add(machine.id);
    }

    for (final (code, _) in _modeles) {
      for (var m = 0; m < machinesIds.length; m++) {
        await base
            .into(base.tempsCycleMachines)
            .insert(
              TempsCycleMachinesCompanion.insert(
                modele: modeleIds[code]!,
                machine: machinesIds[m],
                tempsCycleS: _tempsCycle[code]![m],
              ),
            );
      }
    }

    for (final (nom, valeurs) in _composants) {
      for (var m = 0; m < _modeles.length; m++) {
        await base
            .into(base.composantsModele)
            .insert(
              ComposantsModeleCompanion.insert(
                modele: modeleIds[_modeles[m].$1]!,
                composant: nom,
                description: valeurs[m],
              ),
            );
      }
    }

    final debutPremier = DateTime.utc(2026, 10, 1, 4);
    for (var indexPoste = 0; indexPoste < _postes.length; indexPoste++) {
      final posteId = postesIds[indexPoste];

      var curseur = debutPremier;
      for (var k = 0; k < _quartsParPoste; k++) {
        final duree = k == _indexQuartDeNuit ? _dureeQuartDeNuit : _dureeQuart;
        final fin = curseur.add(duree);
        // Répartition égale des trois modèles, en tournant d'un quart à l'autre.
        final modele = k % _modeles.length;
        final codeModele = _modeles[modele].$1;
        final cycleS = _tempsCycle[codeModele]!.reduce(max);

        final quart = await base
            .into(base.quarts)
            .insertReturning(
              QuartsCompanion.insert(
                poste: posteId,
                debutUtc: curseur,
                finUtc: fin,
              ),
            );

        // Capacité du quart au cycle du goulot ; la production reste entre 85 % et 97 %.
        final capacite = duree.inSeconds ~/ cycleS;
        final produites = capacite * (85 + rng.nextInt(13)) ~/ 100;
        await base
            .into(base.declarationsProduction)
            .insert(
              DeclarationsProductionCompanion.insert(
                quart: quart.id,
                ordreFabrication: ofs[modele],
                piecesProduites: produites,
                piecesRebutees: rng.nextInt(20),
              ),
            );

        var curseurArret = curseur;
        if (k > 0 && _postesAvecChangementDeModele.contains(indexPoste + 1)) {
          // Passage d'un modèle à l'autre : 10 à 20 minutes au début du quart.
          final finChangement = curseurArret.add(
            Duration(minutes: 10 + rng.nextInt(11)),
          );
          await base
              .into(base.arrets)
              .insert(
                ArretsCompanion.insert(
                  quart: quart.id,
                  debutUtc: curseurArret,
                  finUtc: finChangement,
                  categorie: 'changement_serie',
                ),
              );
          curseurArret = finChangement;
        }

        final nombreArrets = 4 + rng.nextInt(2);
        for (var a = 0; a < nombreArrets; a++) {
          final debutArret = curseurArret.add(
            Duration(minutes: 5 + rng.nextInt(20)),
          );
          final finArret = debutArret.add(
            Duration(minutes: 5 + rng.nextInt(40)),
          );
          if (finArret.isAfter(fin)) break;

          await base
              .into(base.arrets)
              .insert(
                ArretsCompanion.insert(
                  quart: quart.id,
                  debutUtc: debutArret,
                  finUtc: finArret,
                  categorie:
                      categoriesArret[rng.nextInt(categoriesArret.length)],
                ),
              );
          curseurArret = finArret;
        }

        curseur = fin;
      }
    }
  });
}
