// Frise d'un quart et minutes perdues par catégorie.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/campagne.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/plages.dart';

void main() {
  DateTime t(int min) =>
      DateTime.utc(2026, 10, 6, 4).add(Duration(minutes: min));
  Arret arret(CategorieArret c, int debut, int fin) =>
      Arret(categorie: c, debutUtc: t(debut), finUtc: t(fin));
  final quart = Quart(debutUtc: t(0), finUtc: t(480));
  final arrets = [
    arret(CategorieArret.microArret, -10, 5),
    arret(CategorieArret.pause, 120, 150),
    arret(CategorieArret.panne, 450, 510),
  ];

  test('les plages couvrent tout le quart, arrêts tronqués', () {
    expect(
      [
        for (final p in plagesDuQuart(quart, arrets))
          (p.categorie, p.duree.inMinutes),
      ],
      [
        (CategorieArret.microArret, 5),
        (null, 115),
        (CategorieArret.pause, 30),
        (null, 300),
        (CategorieArret.panne, 30),
      ],
    );
  });

  test('le Pareto trie les arrêts non planifiés, sans la pause', () {
    final fiche = FicheQuart(
      id: 1,
      posteId: 1,
      quart: quart,
      arrets: arrets,
      declarations: const [],
    );
    expect(
      [
        for (final p in pertesParCategorie([fiche, fiche]))
          (p.categorie, p.duree.inMinutes),
      ],
      [(CategorieArret.panne, 60), (CategorieArret.microArret, 10)],
    );
  });
}
