// Campagne FICTIVE de démonstration, d'après docs/usine_fictive.md : 6 postes, 90 quarts par
// poste du 1er au 30 octobre 2026, un modèle différent à chaque quart. Graine fixe : toujours
// les mêmes données. `jeu_demonstration.dart` l'enregistre dans la base.
//
// Quarts remarquables, au poste 1 sauf mention contraire :
// - 6 octobre : matin, une panne (D 93,8 %) ; après-midi, arrêts de référence (D 86,7 %) ;
//   nuit, sans arrêt (D 100,0 %) ;
// - 7 octobre matin : maintenance pendant tout le quart, TRS non calculable ;
// - nuit du 24 au 25 octobre, tous les postes : 540 min et aucune déclaration, à importer
//   depuis docs/exemples/declarations_nuit_24_octobre.csv ; poste 2 : arrêts à saisir.
import 'dart:math';

import '../../../core/heure_de_paris.dart';
import '../../../core/unites.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/declaration.dart';
import '../domain/entities/quart.dart';

const grainesDemonstration = 2026;

/// Générateur congruentiel (Lehmer) : même suite dans le navigateur et dans les tests.
class _Hasard {
  int _etat = grainesDemonstration;

  int entre(int min, int max) {
    _etat = _etat * 16807 % 2147483647;
    return min + _etat % (max - min + 1);
  }
}

const _postes = [
  ('Approvisionnement', 'Magasin robotisé'),
  ('Brasage', 'Îlot de brasage sélectif'),
  ('Contrôle visuel', 'Station de vision'),
  ('Vissage', 'Cobot de vissage'),
  ('Étalonnage et test', "Banc d'étalonnage automatique"),
  ('Conditionnement', 'Étiqueteuse et conditionneuse automatique'),
];

/// Les 3 modèles : plage de mesure (°C), secondes par pièce sur chaque machine dans l'ordre des
/// postes, et quantité lancée de leur OF. Le goulot est le temps le plus long : 25, 32 et 40 s.
const modelesLigne4 = [
  (
    code: 'CT-12',
    plageMaxC: 120,
    tempsCycleS: [6, 22, 8, 14, 25, 10],
    quantite: 28000,
  ),
  (
    code: 'CT-15',
    plageMaxC: 150,
    tempsCycleS: [7, 26, 8, 14, 32, 10],
    quantite: 20000,
  ),
  (
    code: 'CT-20',
    plageMaxC: 200,
    tempsCycleS: [8, 30, 9, 15, 40, 10],
    quantite: 18000,
  ),
];

const _quartsDeCampagne = 90;

Campagne campagneFictive() {
  final hasard = _Hasard();
  final ordres = [
    for (final (i, m) in modelesLigne4.indexed)
      OrdreFabrication(
        id: i + 1,
        numero: 'OF-${m.code}',
        produit: 'Capteur ${m.code}',
        tempsCycleIdealS: m.tempsCycleS.reduce(max),
        quantiteLancee: m.quantite,
      ),
  ];
  final fiches = <FicheQuart>[];
  var arretId = 0;
  var pannes = 0;

  for (var rang = 0; rang < _quartsDeCampagne; rang++) {
    final jour = DateTime.utc(2026, 10, 1 + rang ~/ 3);
    final creneau = rang % 3; // matin, après-midi, nuit
    DateTime a(int heure) =>
        depuisParis(jour.year, jour.month, jour.day, heure);
    final quart = Quart(
      debutUtc: a(6 + 8 * creneau),
      finUtc: a(14 + 8 * creneau),
    );
    final dureeMin = quart.finUtc.difference(quart.debutUtc).inMinutes;
    final ordre = ordres[rang % ordres.length];
    final nuitAImporter = jour.day == 24 && creneau == 2;

    for (var poste = 1; poste <= _postes.length; poste++) {
      final reference = poste == 1
          ? _quartDeReference(jour.day, creneau)
          : null;
      final prevus =
          reference ??
          (nuitAImporter && poste == 2
              ? const <_ArretPrevu>[]
              : _arretsAuHasard(hasard, dureeMin, poste, rang));
      final arrets = <Arret>[];
      for (final p in prevus) {
        final panne = p.categorie == CategorieArret.panne;
        if (panne) pannes++;
        arrets.add(
          Arret(
            id: ++arretId,
            categorie: p.categorie,
            debutUtc: quart.debutUtc.add(Duration(minutes: p.debutMin)),
            finUtc: quart.debutUtc.add(
              Duration(minutes: p.debutMin + p.dureeMin),
            ),
            // Une panne sur cinquante est sans ticket : à régulariser.
            ticketGmao: panne && pannes % 50 != 0
                ? 'GMAO-${1000 + pannes}'
                : null,
          ),
        );
      }
      final perduMin = prevus.fold(0, (s, p) => s + p.dureeMin);
      final produites =
          secondesDepuisMinutes(dureeMin - perduMin) *
          hasard.entre(84, 98) ~/
          (100 * ordre.tempsCycleIdealS);
      fiches.add(
        FicheQuart(
          id: fiches.length + 1,
          posteId: poste,
          quart: quart,
          arrets: arrets,
          declarations: [
            if (!nuitAImporter && produites > 0)
              Declaration(
                piecesProduites: produites,
                piecesRebutees: produites * hasard.entre(5, 40) ~/ 1000,
                tempsCycleIdealS: ordre.tempsCycleIdealS,
                ordreId: ordre.id,
              ),
          ],
        ),
      );
    }
  }

  return Campagne(
    postes: [
      for (final (i, (nom, machine)) in _postes.indexed)
        Poste(id: i + 1, code: 'P${i + 1}', nom: nom, machine: machine),
    ],
    ordres: ordres,
    fiches: fiches,
  );
}

typedef _ArretPrevu = ({CategorieArret categorie, int debutMin, int dureeMin});

/// Quarts du poste 1 aux valeurs connues de PROJET.md ; nul pour un quart ordinaire.
List<_ArretPrevu>? _quartDeReference(int jour, int creneau) => switch ((
  jour,
  creneau,
)) {
  (6, 0) => [(categorie: .panne, debutMin: 450, dureeMin: 30)],
  (6, 1) => [
    (categorie: .pause, debutMin: 150, dureeMin: 30),
    (categorie: .panne, debutMin: 280, dureeMin: 45),
    (categorie: .changementSerie, debutMin: 415, dureeMin: 15),
  ],
  (6, 2) => [],
  (7, 0) => [(categorie: .maintenancePreventive, debutMin: 0, dureeMin: 480)],
  _ => null,
};

/// Arrêts ordinaires, un par tranche du quart : ils ne se chevauchent jamais.
List<_ArretPrevu> _arretsAuHasard(
  _Hasard hasard,
  int dureeQuartMin,
  int poste,
  int rang,
) {
  final prevus = <(CategorieArret, int)>[
    // Nouveau modèle à chaque quart : les composants changent aux postes 1, 2 et 4.
    if (rang > 0 && poste <= 2) (.changementSerie, hasard.entre(10, 20)),
    if (poste == 5 && rang % 3 == 0) (.etalonnage, 20),
    for (var i = hasard.entre(1, 2); i > 0; i--) _imprevu(hasard),
    (.pause, 30),
    for (var i = hasard.entre(1, 3); i > 0; i--) _imprevu(hasard),
  ];
  if (rang > 0 && poste == 4) {
    // Remplace un petit arrêt, sans nouveau tirage : le volume du jeu et le TRS des autres
    // postes ne changent pas.
    final petit = prevus.indexWhere(
      (p) => p.$1 == .microArret || p.$1 == .attenteMatiere,
    );
    prevus[max(petit, 0)] = (.changementSerie, 10 + rang * 7 % 11);
  }
  final trancheMin = dureeQuartMin ~/ prevus.length;
  return [
    for (final (i, (categorie, dureeMin)) in prevus.indexed)
      (
        categorie: categorie,
        debutMin: i * trancheMin + hasard.entre(0, trancheMin - dureeMin),
        dureeMin: dureeMin,
      ),
  ];
}

(CategorieArret, int) _imprevu(_Hasard hasard) => switch (hasard.entre(1, 4)) {
  1 => (.panne, hasard.entre(10, 45)),
  2 => (.attenteMatiere, hasard.entre(8, 20)),
  _ => (.microArret, hasard.entre(2, 6)),
};
