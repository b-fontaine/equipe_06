// Les 8 cas chiffrés de l'énoncé, appliqués à la règle complète du TRS d'un quart.
// Les cas d'acceptation officiels restent à écrire par l'équipe dans test/acceptance/.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/declaration.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/trs_du_quart.dart';

final _debut = DateTime.utc(2026, 10, 6, 4);

Arret _arret(CategorieArret categorie, int debutMin, int dureeMin) => Arret(
  categorie: categorie,
  debutUtc: _debut.add(Duration(minutes: debutMin)),
  finUtc: _debut.add(Duration(minutes: debutMin + dureeMin)),
);

Declaration _pieces(int produites, int rebutees, int cycleS) => Declaration(
  piecesProduites: produites,
  piecesRebutees: rebutees,
  tempsCycleIdealS: cycleS,
);

void main() {
  final jour = Quart(
    debutUtc: _debut,
    finUtc: _debut.add(const Duration(minutes: 480)),
  );
  final nuit = Quart(
    debutUtc: DateTime.utc(2026, 10, 24, 20),
    finUtc: DateTime.utc(2026, 10, 25, 5),
  );

  final cas = [
    (
      nom: '1 · aucun arrêt',
      quart: jour,
      arrets: <Arret>[],
      pieces: [_pieces(900, 9, 30)],
      tempsMin: (480, 480, 480),
      attendu: (1000, 938, 990, 928),
      plafonnee: false,
    ),
    (
      nom: '2 · pause, panne et changement de série',
      quart: jour,
      arrets: [
        _arret(CategorieArret.pause, 60, 30),
        _arret(CategorieArret.panne, 120, 45),
        _arret(CategorieArret.changementSerie, 200, 15),
      ],
      pieces: [_pieces(330, 33, 60)],
      tempsMin: (480, 450, 390),
      attendu: (867, 846, 900, 660),
      plafonnee: false,
    ),
    (
      nom: '3 · arrêt tronqué à la fin du quart',
      quart: jour,
      arrets: [_arret(CategorieArret.panne, 450, 60)],
      pieces: [_pieces(1200, 0, 20)],
      tempsMin: (480, 480, 450),
      attendu: (938, 889, 1000, 833),
      plafonnee: false,
    ),
    (
      nom: '4 · performance plafonnée',
      quart: jour,
      arrets: <Arret>[],
      pieces: [_pieces(1000, 50, 30)],
      tempsMin: (480, 480, 480),
      attendu: (1000, 1000, 950, 950),
      plafonnee: true,
    ),
    (
      nom: '5 · deux ordres de fabrication',
      quart: jour,
      arrets: [_arret(CategorieArret.attenteMatiere, 60, 60)],
      pieces: [_pieces(400, 4, 30), _pieces(200, 20, 45)],
      tempsMin: (480, 480, 420),
      attendu: (875, 833, 960, 700),
      plafonnee: false,
    ),
    (
      nom: '6 · quart entièrement planifié : non calculable',
      quart: jour,
      arrets: [_arret(CategorieArret.maintenancePreventive, 0, 480)],
      pieces: <Declaration>[],
      tempsMin: (480, 0, 0),
      attendu: (null, null, null, null),
      plafonnee: false,
    ),
    (
      nom: '7 · panne pendant tout le quart : 0,0 %',
      quart: jour,
      arrets: [_arret(CategorieArret.panne, 0, 480)],
      pieces: <Declaration>[],
      tempsMin: (480, 480, 0),
      attendu: (0, 0, 0, 0),
      plafonnee: false,
    ),
    (
      nom: '8 · nuit du changement d’heure, 540 minutes',
      quart: nuit,
      arrets: <Arret>[],
      pieces: [_pieces(1000, 10, 30)],
      tempsMin: (540, 540, 540),
      attendu: (1000, 926, 990, 917),
      plafonnee: false,
    ),
  ];

  for (final c in cas) {
    test('cas ${c.nom}', () {
      final r = calculerTrsDuQuart(c.quart, c.pieces, c.arrets);
      expect((
        r.ouverture.inMinutes,
        r.requis.inMinutes,
        r.marche.inMinutes,
      ), c.tempsMin);
      expect((r.disponibilite, r.performance, r.qualite, r.trs), c.attendu);
      expect(r.performancePlafonnee, c.plafonnee);
    });
  }

  test('aucune pièce produite : qualité et TRS à 0,0 %', () {
    final r = calculerTrsDuQuart(jour, [_pieces(0, 0, 30)], []);
    expect((r.disponibilite, r.performance, r.qualite, r.trs), (1000, 0, 0, 0));
  });
}
