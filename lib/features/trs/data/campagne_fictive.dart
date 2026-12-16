// Campagne FICTIVE de démonstration, d'après docs/usine_fictive.md : 6 postes, 90 quarts par
// poste du 28 septembre au 27 octobre 2026. Graine fixe : toujours les mêmes données.
//
// Quarts remarquables, au poste 1 sauf mention contraire :
// - 6 octobre : matin, panne tronquée (D 93,8 %) ; après-midi, arrêts de référence (D 86,7 %) ;
//   nuit, sans arrêt (D 100,0 %) ;
// - 7 octobre matin : maintenance pendant tout le quart, TRS non calculable ;
// - nuit du 24 au 25 octobre, tous les postes : 540 min et aucune déclaration, à importer
//   depuis docs/exemples/declarations_nuit_24_octobre.csv ; poste 2 : arrêts à saisir.
import '../../../core/heure_de_paris.dart';
import '../../../core/unites.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/declaration.dart';
import '../domain/entities/quart.dart';

/// Générateur congruentiel (Lehmer) : même suite dans le navigateur et dans les tests.
class _Hasard {
  int _etat = 2026;

  int entre(int min, int max) {
    _etat = _etat * 16807 % 2147483647;
    return min + _etat % (max - min + 1);
  }
}

const _postes = [
  ('Approvisionnement', 'Magasin robotisé de composants'),
  ('Brasage', 'Îlot de brasage sélectif'),
  ('Contrôle visuel', 'Station de vision'),
  ('Vissage', 'Cobot de vissage'),
  ('Étalonnage', 'Banc d’étalonnage automatique'),
  ('Conditionnement', 'Étiqueteuse et conditionneuse automatique'),
];

/// Modèle, temps de cycle idéal en secondes (goulot de la ligne) et quantité d'un OF.
const _modeles = [
  ('CT-12', 25, 13000),
  ('CT-15', 32, 10000),
  ('CT-20', 40, 8000),
];

const _quartsDeCampagne = 90;
const _quartsParOf = 15;

Campagne campagneFictive() {
  final hasard = _Hasard();
  final ordres = [
    for (var i = 0; i < _quartsDeCampagne ~/ _quartsParOf; i++)
      OrdreFabrication(
        id: i + 1,
        numero: 'OF-${412 + i}',
        produit: 'Capteur ${_modeles[i % 3].$1}',
        tempsCycleIdealS: _modeles[i % 3].$2,
        quantiteLancee: _modeles[i % 3].$3,
      ),
  ];
  final fiches = <FicheQuart>[];
  var arretId = 0;
  var pannes = 0;

  for (var rang = 0; rang < _quartsDeCampagne; rang++) {
    final jour = DateTime.utc(2026, 9, 28 + rang ~/ 3);
    final creneau = rang % 3; // matin, après-midi, nuit
    DateTime a(int heure) =>
        depuisParis(jour.year, jour.month, jour.day, heure);
    final quart = Quart(
      debutUtc: a(6 + 8 * creneau),
      finUtc: a(14 + 8 * creneau),
    );
    final dureeMin = quart.finUtc.difference(quart.debutUtc).inMinutes;
    final ordre = ordres[rang ~/ _quartsParOf];
    final nuitAImporter = jour.month == 10 && jour.day == 24 && creneau == 2;

    for (var poste = 1; poste <= _postes.length; poste++) {
      final reference = poste == 1 && jour.month == 10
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
        Poste(id: i + 1, code: 'L4-P${i + 1}', nom: nom, machine: machine),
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
  (6, 0) => [(categorie: .panne, debutMin: 450, dureeMin: 60)],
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
    // Nouvel OF : les composants changent aux postes 1 et 2.
    if (rang > 0 && rang % _quartsParOf == 0 && poste <= 2)
      (.changementSerie, hasard.entre(10, 20)),
    if (poste == 5 && rang % 3 == 0) (.etalonnage, 20),
    for (var i = hasard.entre(1, 2); i > 0; i--) _imprevu(hasard),
    (.pause, 30),
    for (var i = hasard.entre(1, 3); i > 0; i--) _imprevu(hasard),
  ];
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
