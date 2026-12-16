// S1 : création, modification et suppression des postes, quarts, OF et déclarations, sur une base en mémoire.
// Les suppressions refusées par la base (lien vers des données) lèvent SqliteException.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/trs/data/campagne_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/campagne.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/declaration.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';

void main() {
  late BaseDeDonnees base;
  late CampagneRepositoryDrift repository;

  setUp(() async {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = CampagneRepositoryDrift(base);
    // Première lecture : la base reçoit la campagne fictive, comme au premier démarrage de l'application.
    await repository.lire();
  });
  tearDown(() => base.close());

  final debut = DateTime.utc(2026, 10, 6, 4);
  final fin = DateTime.utc(2026, 10, 6, 12);

  Future<int> nouveauPoste(String code) => repository.creerPoste(
    code: code,
    nom: 'Poste $code',
    machine: 'Machine $code',
  );

  Future<Campagne> relire() => repository.lire();

  group('postes', () {
    test('un poste créé avec sa machine apparaît dans la campagne', () async {
      await nouveauPoste('P7');

      final poste = (await relire()).postes.singleWhere((p) => p.code == 'P7');
      expect(poste.nom, 'Poste P7');
      expect(poste.machine, 'Machine P7');
    });

    test('un code de poste en double est refusé', () async {
      await nouveauPoste('P7');

      await expectLater(nouveauPoste('P7'), throwsA(isA<Exception>()));
    });

    test(
      'renommer un poste et changer sa machine met à jour la campagne',
      () async {
        final id = await nouveauPoste('P7');

        await repository.modifierPoste(
          id,
          nom: 'Contrôle final',
          machine: 'Station de test',
        );

        final poste = (await relire()).postes.singleWhere((p) => p.id == id);
        expect(poste.nom, 'Contrôle final');
        expect(poste.machine, 'Station de test');
      },
    );

    test('supprimer un poste sans quart le retire', () async {
      final id = await nouveauPoste('P7');

      await repository.supprimerPoste(id);

      expect((await relire()).postes.any((p) => p.id == id), isFalse);
    });

    test('supprimer un poste qui a des quarts est refusé', () async {
      final id = await nouveauPoste('P7');
      await repository.creerQuart(id, Quart(debutUtc: debut, finUtc: fin));

      await expectLater(
        repository.supprimerPoste(id),
        throwsA(isA<Exception>()),
      );
      expect((await relire()).postes.any((p) => p.id == id), isTrue);
    });
  });

  group('quarts', () {
    test('supprimer un quart sans arrêt ni déclaration le retire', () async {
      final id = await nouveauPoste('P7');
      await repository.creerQuart(id, Quart(debutUtc: debut, finUtc: fin));
      final quartId = (await relire()).fiches
          .singleWhere((f) => f.posteId == id)
          .id;

      await repository.supprimerQuart(quartId);

      expect((await relire()).fiches.where((f) => f.posteId == id), isEmpty);
    });

    test('supprimer un quart qui a un arrêt est refusé', () async {
      final id = await nouveauPoste('P7');
      await repository.creerQuart(id, Quart(debutUtc: debut, finUtc: fin));
      final quartId = (await relire()).fiches
          .singleWhere((f) => f.posteId == id)
          .id;
      await repository.enregistrerArret(
        quartId,
        Arret(
          categorie: CategorieArret.panne,
          debutUtc: debut,
          finUtc: debut.add(const Duration(minutes: 30)),
        ),
      );

      await expectLater(
        repository.supprimerQuart(quartId),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('ordres de fabrication et déclarations', () {
    test('modifier un OF change ses valeurs, son numéro reste fixe', () async {
      await repository.creerOrdre(
        numero: 'OF-9',
        produit: 'CT-12',
        quantiteLancee: 1000,
        tempsCycleIdealS: 25,
      );
      final id = (await relire()).ordres
          .singleWhere((o) => o.numero == 'OF-9')
          .id;

      await repository.modifierOrdre(
        id,
        produit: 'CT-15',
        quantiteLancee: 900,
        tempsCycleIdealS: 32,
      );

      final of = (await relire()).ordres.singleWhere((o) => o.id == id);
      expect(
        (of.numero, of.produit, of.quantiteLancee, of.tempsCycleIdealS),
        ('OF-9', 'CT-15', 900, 32),
      );
    });

    test('supprimer un OF sans déclaration le retire', () async {
      await repository.creerOrdre(
        numero: 'OF-8',
        produit: 'CT-12',
        quantiteLancee: 1000,
        tempsCycleIdealS: 25,
      );
      final id = (await relire()).ordres
          .singleWhere((o) => o.numero == 'OF-8')
          .id;

      await repository.supprimerOrdre(id);

      expect((await relire()).ordres.any((o) => o.id == id), isFalse);
    });

    test('supprimer un OF utilisé par une déclaration est refusé', () async {
      await repository.creerOrdre(
        numero: 'OF-7',
        produit: 'CT-12',
        quantiteLancee: 1000,
        tempsCycleIdealS: 25,
      );
      final campagne = await relire();
      final ordre = campagne.ordres.singleWhere((o) => o.numero == 'OF-7');
      final quartId = campagne.fiches.first.id;
      await repository.enregistrerDeclarations([
        (
          quartId: quartId,
          declaration: Declaration(
            piecesProduites: 10,
            piecesRebutees: 0,
            tempsCycleIdealS: 25,
            ordreId: ordre.id,
          ),
        ),
      ]);

      await expectLater(
        repository.supprimerOrdre(ordre.id),
        throwsA(isA<Exception>()),
      );
    });

    test('supprimer une déclaration la retire du quart', () async {
      await repository.creerOrdre(
        numero: 'OF-6',
        produit: 'CT-12',
        quantiteLancee: 1000,
        tempsCycleIdealS: 25,
      );
      final campagne = await relire();
      final ordre = campagne.ordres.singleWhere((o) => o.numero == 'OF-6');
      final quartId = campagne.fiches.first.id;
      await repository.enregistrerDeclarations([
        (
          quartId: quartId,
          declaration: Declaration(
            piecesProduites: 10,
            piecesRebutees: 0,
            tempsCycleIdealS: 25,
            ordreId: ordre.id,
          ),
        ),
      ]);

      await repository.supprimerDeclaration(quartId, ordre.id);

      final fiche = (await relire()).fiches.singleWhere((f) => f.id == quartId);
      expect(fiche.declarations.any((d) => d.ordreId == ordre.id), isFalse);
    });
  });
}
