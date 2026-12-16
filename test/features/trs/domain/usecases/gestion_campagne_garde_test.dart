// S1 et S2 : les opérations de gestion sont réservées au responsable ; l'opérateur est refusé et rien n'est écrit.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/trs/data/campagne_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/saisie_refusee.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_poste.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/modifier_ordre.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/modifier_poste.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_declaration.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_ordre.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_poste.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_quart.dart';

void main() {
  late BaseDeDonnees base;
  late CampagneRepositoryDrift repository;
  final responsable = UtilisateurCourantSimule(role: Role.responsable);
  final operateur = UtilisateurCourantSimule(role: Role.operateur, posteId: 1);

  setUp(() async {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = CampagneRepositoryDrift(base);
    // Première lecture : la base reçoit la campagne fictive, comme au premier démarrage.
    await repository.lire();
  });
  tearDown(() => base.close());

  test('le responsable crée un poste ; le code est obligatoire', () async {
    final id = await CreerPoste(repository, utilisateur: responsable)(
      code: 'P8',
      nom: 'Contrôle final',
      machine: 'Station de test',
    );
    expect(id, isPositive);

    await expectLater(
      CreerPoste(repository, utilisateur: responsable)(
        code: ' ',
        nom: 'X',
        machine: '',
      ),
      throwsA(isA<SaisieRefusee>()),
    );
  });

  test(
    'l’opérateur ne peut créer, modifier ou supprimer aucun élément de gestion',
    () async {
      final id = await repository.creerPoste(
        code: 'P8',
        nom: 'Test',
        machine: '',
      );
      await repository.creerOrdre(
        numero: 'OF-5',
        produit: 'CT-12',
        quantiteLancee: 10,
        tempsCycleIdealS: 25,
      );
      final ordreId = (await repository.lire()).ordres
          .singleWhere((o) => o.numero == 'OF-5')
          .id;

      await expectLater(
        CreerPoste(repository, utilisateur: operateur)(
          code: 'P9',
          nom: 'X',
          machine: '',
        ),
        throwsA(isA<AccesRefuse>()),
      );
      await expectLater(
        ModifierPoste(repository, utilisateur: operateur)(
          id,
          nom: 'X',
          machine: '',
        ),
        throwsA(isA<AccesRefuse>()),
      );
      await expectLater(
        SupprimerPoste(repository, utilisateur: operateur)(id),
        throwsA(isA<AccesRefuse>()),
      );
      await expectLater(
        SupprimerQuart(repository, utilisateur: operateur)(1),
        throwsA(isA<AccesRefuse>()),
      );
      await expectLater(
        ModifierOrdre(repository, utilisateur: operateur)(
          ordreId,
          produit: 'X',
          quantiteLancee: 1,
          tempsCycleIdealS: 1,
        ),
        throwsA(isA<AccesRefuse>()),
      );
      await expectLater(
        SupprimerOrdre(repository, utilisateur: operateur)(ordreId),
        throwsA(isA<AccesRefuse>()),
      );
      await expectLater(
        SupprimerDeclaration(repository, utilisateur: operateur)(1, ordreId),
        throwsA(isA<AccesRefuse>()),
      );
      expect((await repository.lire()).postes.any((p) => p.id == id), isTrue);
    },
  );

  test('un OF modifié doit garder un cycle strictement positif', () async {
    await repository.creerOrdre(
      numero: 'OF-4',
      produit: 'CT-12',
      quantiteLancee: 10,
      tempsCycleIdealS: 25,
    );
    final ordreId = (await repository.lire()).ordres
        .singleWhere((o) => o.numero == 'OF-4')
        .id;

    await expectLater(
      ModifierOrdre(repository, utilisateur: responsable)(
        ordreId,
        produit: 'CT-12',
        quantiteLancee: 10,
        tempsCycleIdealS: 0,
      ),
      throwsA(isA<SaisieRefusee>()),
    );
  });
}
