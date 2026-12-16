// Réinitialiser : la base retrouve exactement la campagne fictive de départ, pour le responsable seul.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/trs/data/campagne_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/campagne.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/reinitialiser_donnees.dart';

void main() {
  late BaseDeDonnees base;
  late CampagneRepositoryDrift repository;
  late Campagne depart;

  setUp(() async {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = CampagneRepositoryDrift(base);
    depart = await repository.lire();
  });
  tearDown(() => base.close());

  Future<void> modifier() async {
    await repository.creerPoste(code: 'P7', nom: 'Ajouté', machine: 'Essai');
    await repository.modifierPoste(1, nom: 'Renommé', machine: 'Autre');
    await repository.creerOrdre(
      numero: 'OF-9',
      produit: 'Essai',
      quantiteLancee: 1,
      tempsCycleIdealS: 1,
    );
    await repository.supprimerArret(depart.fiches.first.arrets.first.id!);
    final avecPieces = depart.fiches.firstWhere(
      (f) => f.declarations.isNotEmpty,
    );
    await repository.supprimerDeclaration(
      avecPieces.id,
      avecPieces.declarations.first.ordreId!,
    );
  }

  test('le responsable retrouve la campagne de départ', () async {
    await modifier();
    expect(await repository.lire(), isNot(depart));

    await ReinitialiserDonnees(
      repository,
      utilisateur: UtilisateurCourantSimule(role: Role.responsable),
    )();

    expect(await repository.lire(), depart);
    expect(await base.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('l’opérateur est refusé et rien n’est effacé', () async {
    await modifier();
    final avant = await repository.lire();

    await expectLater(
      ReinitialiserDonnees(
        repository,
        utilisateur: UtilisateurCourantSimule(role: Role.operateur, posteId: 1),
      )(),
      throwsA(isA<AccesRefuse>()),
    );
    expect(await repository.lire(), avant);
  });
}
