// La campagne fictive, son enregistrement en base et la saisie, sur une base en mémoire.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/trs/data/campagne_fictive.dart';
import 'package:projet_fil_rouge/features/trs/data/campagne_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/data/lecteur_csv_texte.dart';
import 'package:projet_fil_rouge/features/trs/data/table_arrets.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/campagne.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/declaration.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/saisie_refusee.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/trs_du_quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_ordre.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/enregistrer_arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/enregistrer_declaration.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/importer_declarations.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_arret.dart';

void main() {
  late BaseDeDonnees base;
  late CampagneRepositoryDrift repository;

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = CampagneRepositoryDrift(base);
  });
  tearDown(() => base.close());

  FicheQuart fiche(Campagne c, int poste, DateTime debutUtc) => c.fiches
      .singleWhere((f) => f.posteId == poste && f.quart.debutUtc == debutUtc);
  TrsDuQuart trs(FicheQuart f) =>
      calculerTrsDuQuart(f.quart, f.declarations, f.arrets);

  final matin6 = DateTime.utc(2026, 10, 6, 4);
  final nuit24 = DateTime.utc(2026, 10, 24, 20);

  test('les catégories de la base sont celles du domaine, même ordre', () {
    expect(categoriesArret, [
      for (final c in CategorieArret.values)
        c.name.replaceAllMapped(
          RegExp('[A-Z]'),
          (m) => '_${m[0]!.toLowerCase()}',
        ),
    ]);
  });

  group('campagne fictive', () {
    final campagne = campagneFictive();

    test('6 postes, 90 quarts chacun, environ 3 000 lignes', () {
      expect(campagne.postes, hasLength(6));
      for (final p in campagne.postes) {
        expect(campagne.fiches.where((f) => f.posteId == p.id), hasLength(90));
      }
      final lignes = campagne.fiches.fold(
        0,
        (s, f) => s + f.arrets.length + f.declarations.length,
      );
      expect(lignes, inInclusiveRange(2700, 3300));
    });

    test('les mêmes données à chaque génération', () {
      expect(campagneFictive(), campagne);
    });

    test('aucun arrêt ne chevauche le suivant du même quart', () {
      for (final f in campagne.fiches) {
        for (var i = 1; i < f.arrets.length; i++) {
          expect(
            f.arrets[i].debutUtc.isBefore(f.arrets[i - 1].finUtc),
            isFalse,
          );
        }
      }
    });

    test('aucune performance plafonnée : ce serait une erreur d’unités', () {
      for (final f in campagne.fiches) {
        expect(trs(f).performancePlafonnee, isFalse);
      }
    });

    test('changement de série aux postes 1, 2 et 4 (issue #21)', () {
      Iterable<Arret> changements(FicheQuart f) =>
          f.arrets.where((a) => a.categorie == CategorieArret.changementSerie);
      expect(
        {
          for (final f in campagne.fiches)
            if (changements(f).isNotEmpty) f.posteId,
        },
        {1, 2, 4},
      );
      // Un par quart au poste 4, sauf le tout premier de la campagne.
      final poste4 = campagne.fiches.where((f) => f.posteId == 4).toList();
      expect(changements(poste4.first), isEmpty);
      for (final f in poste4.skip(1)) {
        final a = changements(f).single;
        expect(
          a.finUtc.difference(a.debutUtc).inMinutes,
          inInclusiveRange(10, 20),
        );
      }
    });

    test('quarts de référence de PROJET.md', () {
      final matin = trs(fiche(campagne, 1, matin6));
      expect(matin.disponibilite, 938);
      final apresMidi = trs(
        fiche(campagne, 1, matin6.add(const Duration(hours: 8))),
      );
      expect(apresMidi.disponibilite, 867);
      expect(apresMidi.requis.inMinutes, 450);
      expect(apresMidi.marche.inMinutes, 390);
      final nuit = trs(
        fiche(campagne, 1, matin6.add(const Duration(hours: 16))),
      );
      expect(nuit.disponibilite, 1000);
      final ferme = trs(
        fiche(campagne, 1, matin6.add(const Duration(days: 1))),
      );
      expect(ferme.trs, isNull);
      expect(trs(fiche(campagne, 2, nuit24)).ouverture.inMinutes, 540);
    });
  });

  test('la base relue contient exactement la campagne générée', () async {
    final premiere = await repository.lire();
    expect(await repository.lire(), premiere);
    expect(await base.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('modifier la durée d’un arrêt change la disponibilité', () async {
    final avant = fiche(await repository.lire(), 1, matin6);
    final panne = avant.arrets.single;
    await EnregistrerArret(repository)(
      avant,
      Arret(
        id: panne.id,
        categorie: panne.categorie,
        debutUtc: panne.debutUtc.subtract(const Duration(minutes: 90)),
        finUtc: panne.finUtc,
      ),
    );
    final apres = fiche(await repository.lire(), 1, matin6);
    expect(apres.arrets, hasLength(1));
    expect(trs(apres).marche.inMinutes, 360);
    expect(trs(apres).disponibilite, 750);

    await SupprimerArret(repository)(panne.id!);
    final sans = fiche(await repository.lire(), 1, matin6);
    expect(trs(sans).disponibilite, 1000);
  });

  test(
    'à pièces égales, une panne garde le TRS et une pause le change',
    () async {
      Future<TrsDuQuart> apresAjout(CategorieArret categorie) async {
        final f = fiche(await repository.lire(), 1, matin6);
        final debut = f.arrets.first.debutUtc;
        await EnregistrerArret(repository)(
          f,
          Arret(
            categorie: categorie,
            debutUtc: debut.subtract(const Duration(minutes: 15)),
            finUtc: debut,
          ),
        );
        return trs(fiche(await repository.lire(), 1, matin6));
      }

      final avant = trs(fiche(await repository.lire(), 1, matin6));
      final avecPanne = await apresAjout(CategorieArret.panne);
      expect(avecPanne.disponibilite, lessThan(avant.disponibilite!));
      expect(avecPanne.performance, greaterThan(avant.performance!));
      expect(avecPanne.trs, avant.trs);

      final avecPause = await apresAjout(CategorieArret.pause);
      expect(avecPause.trs, greaterThan(avant.trs!));
    },
  );

  test('un arrêt qui chevauche, hors du quart ou inversé est refusé', () async {
    final f = fiche(await repository.lire(), 1, matin6);
    Future<void> saisir(int debutMin, int finMin) =>
        EnregistrerArret(repository)(
          f,
          Arret(
            categorie: CategorieArret.panne,
            debutUtc: matin6.add(Duration(minutes: debutMin)),
            finUtc: matin6.add(Duration(minutes: finMin)),
          ),
        );
    await expectLater(saisir(440, 460), throwsA(isA<SaisieRefusee>()));
    await expectLater(saisir(600, 660), throwsA(isA<SaisieRefusee>()));
    await expectLater(saisir(30, 30), throwsA(isA<SaisieRefusee>()));
    expect(fiche(await repository.lire(), 1, matin6).arrets, f.arrets);
  });

  test('rejouer le cas 1 de l’énoncé par la saisie : TRS 92,8 %', () async {
    final campagne = await repository.lire();
    final debut = DateTime.utc(2026, 12, 16, 7);
    await CreerQuart(repository)(
      campagne,
      1,
      Quart(debutUtc: debut, finUtc: debut.add(const Duration(hours: 8))),
    );
    await CreerOrdre(repository)(
      campagne,
      numero: 'OF-TEST',
      produit: 'Capteur CT-12',
      quantiteLancee: 1000,
      tempsCycleIdealS: 30,
    );
    var c = await repository.lire();
    final ordre = c.ordres.singleWhere((o) => o.numero == 'OF-TEST');
    Declaration pieces(int produites, int rebutees) => Declaration(
      piecesProduites: produites,
      piecesRebutees: rebutees,
      tempsCycleIdealS: ordre.tempsCycleIdealS,
      ordreId: ordre.id,
    );
    final declarer = EnregistrerDeclaration(repository);
    await declarer(fiche(c, 1, debut), pieces(500, 0));
    // Même OF : la déclaration est corrigée, pas ajoutée.
    await declarer(fiche(c, 1, debut), pieces(900, 9));
    c = await repository.lire();
    expect(fiche(c, 1, debut).declarations, hasLength(1));
    expect(trs(fiche(c, 1, debut)).trs, 928);

    await expectLater(
      declarer(fiche(c, 1, debut), pieces(10, 11)),
      throwsA(isA<SaisieRefusee>()),
    );
    await expectLater(
      CreerQuart(repository)(
        c,
        1,
        Quart(debutUtc: debut, finUtc: debut.add(const Duration(hours: 1))),
      ),
      throwsA(isA<SaisieRefusee>()),
    );
  });

  group('import CSV', () {
    late ImporterDeclarations importer;
    setUp(() => importer = ImporterDeclarations(repository, LecteurCsvTexte()));

    test(
      'le fichier d’exemple : 6 lignes importées, 6 motifs de rejet',
      () async {
        final contenu = File('docs/exemples/declarations_nuit_24_octobre.csv')
            .readAsStringSync();
        final rapport = await importer(contenu);
        expect(rapport.importees, 6);
        expect(
          [for (final r in rapport.rejets) (r.ligne, r.motif)],
          [
            (8, MotifRejet.posteInconnu),
            (9, MotifRejet.quartInconnu),
            (10, MotifRejet.declarationEnDouble),
            (11, MotifRejet.ofInconnu),
            (12, MotifRejet.quantiteInvalide),
            (13, MotifRejet.rebutsSuperieursProduites),
          ],
        );
        final f = fiche(await repository.lire(), 2, nuit24);
        expect(f.declarations.single.piecesProduites, 560);
        // 560 pièces × 40 s = 22 400 s sur 32 400 s ; qualité 518 / 560.
        expect(
          (trs(f).performance, trs(f).qualite, trs(f).trs),
          (691, 925, 640),
        );

        // Réimporté, le fichier ne compte rien deux fois.
        expect((await importer(contenu)).importees, 0);
      },
    );

    test('accepte le point-virgule, les guillemets et Windows', () async {
      final rapport = await importer(
        '﻿"poste";"quart_debut_utc";"numero_of";"pieces_produites";"pieces_rebutees"\r\n'
        'P1;2026-10-24T20:00:00Z;OF-CT-20;700;7\r\n'
        'P2;2026-10-24T20:00:00;OF-CT-20;700;7\r\n'
        'P3;2026-10-24T20:00:00Z;OF-CT-20\r\n',
      );
      expect(rapport.importees, 1);
      expect(rapport.rejets, [
        (ligne: 3, motif: MotifRejet.quartInconnu),
        (ligne: 4, motif: MotifRejet.quantiteInvalide),
      ]);
    });

    test('refuse un fichier sans les colonnes attendues, ou vide', () async {
      for (final contenu in ['', 'poste,numero_of\nP1,OF-CT-20']) {
        await expectLater(importer(contenu), throwsA(isA<SaisieRefusee>()));
      }
    });

    test('200 Ko acceptés, un caractère de plus refusé', () async {
      const entete =
          'poste,quart_debut_utc,numero_of,pieces_produites,pieces_rebutees';
      final limite = entete.padRight(
        ImporterDeclarations.tailleMaxCaracteres,
        '\n',
      );
      expect((await importer(limite)).importees, 0);
      await expectLater(
        importer('$limite\n'),
        throwsA(
          isA<SaisieRefusee>().having(
            (e) => e.motif,
            'motif',
            contains('200 Ko'),
          ),
        ),
      );
    });

    // Les chiffres annoncés dans docs/SCENARIO_DEMONSTRATION.md.
    test(
      'scénario de démonstration : la panne passe de 115 à 150 min',
      () async {
        await importer(
          File('docs/exemples/declarations_nuit_24_octobre.csv')
              .readAsStringSync(),
        );
        Future<FicheQuart> relire() async =>
            fiche(await repository.lire(), 2, nuit24);
        Future<void> saisir(
          CategorieArret categorie,
          int debutMin,
          int dureeMin, {
          int? id,
        }) async {
          final debut = nuit24.add(Duration(minutes: debutMin));
          await EnregistrerArret(repository)(
            await relire(),
            Arret(
              id: id,
              categorie: categorie,
              debutUtc: debut,
              finUtc: debut.add(Duration(minutes: dureeMin)),
            ),
          );
        }

        // À Paris : 23:00, puis 04:00 et 05:00 après le passage à l'heure d'hiver.
        await saisir(CategorieArret.panne, 60, 115);
        await saisir(CategorieArret.pause, 420, 30);
        await saisir(CategorieArret.changementSerie, 480, 20);
        final avant = await relire();
        expect(
          (
            trs(avant).disponibilite,
            trs(avant).performance,
            trs(avant).qualite,
            trs(avant).trs,
          ),
          (735, 996, 925, 677),
        );

        await saisir(CategorieArret.panne, 60, 150, id: avant.arrets.first.id);
        final apres = trs(await relire());
        expect(
          (apres.disponibilite, apres.performance, apres.trs),
          (667, 1000, 617),
        );
        expect(apres.performancePlafonnee, isTrue);
      },
    );
  });
}
