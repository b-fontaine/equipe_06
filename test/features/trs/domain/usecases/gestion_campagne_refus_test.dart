// S1 : une suppression qui casserait des données liées est refusée avec un motif lisible,
// jamais avec l'erreur brute de la base.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/trs/data/campagne_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/saisie_refusee.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_poste.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_ordre.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_poste.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_quart.dart';

void main() {
  late BaseDeDonnees base;
  late CampagneRepositoryDrift repository;
  final responsable = UtilisateurCourantSimule(role: Role.responsable);

  Matcher refus(String extrait) => throwsA(
    isA<SaisieRefusee>().having((r) => r.motif, 'motif', contains(extrait)),
  );

  setUp(() async {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = CampagneRepositoryDrift(base);
    await repository.lire();
  });
  tearDown(() => base.close());

  Future<void> viderQuarts({int? poste}) async {
    await base.delete(base.arrets).go();
    await base.delete(base.declarationsProduction).go();
    final quarts = base.delete(base.quarts);
    if (poste != null) quarts.where((t) => t.poste.equals(poste));
    await quarts.go();
  }

  test('un code de poste déjà pris est refusé', () async {
    await expectLater(
      CreerPoste(repository, utilisateur: responsable)(
        code: 'P1',
        nom: 'Doublon',
        machine: '',
      ),
      refus('P1 existe déjà'),
    );
  });

  test('un poste qui a des quarts est refusé', () async {
    await expectLater(
      SupprimerPoste(repository, utilisateur: responsable)(1),
      refus('des quarts'),
    );
  });

  test('un poste de la démonstration sans quart se supprime, avec sa machine et ses temps', () async {
    await viderQuarts(poste: 2);

    await SupprimerPoste(repository, utilisateur: responsable)(2);

    expect(
      (await repository.lire()).postes.map((p) => p.id),
      isNot(contains(2)),
    );
    final machines = await base.select(base.machines).get();
    expect(machines.map((m) => m.poste), isNot(contains(2)));
  });

  test('le dernier poste ne peut pas être supprimé', () async {
    await viderQuarts();
    for (var id = 1; id <= 5; id++) {
      await SupprimerPoste(repository, utilisateur: responsable)(id);
    }

    await expectLater(
      SupprimerPoste(repository, utilisateur: responsable)(6),
      refus('au moins un poste'),
    );
  });

  test('un quart qui a des arrêts ou des déclarations est refusé', () async {
    final fiche = (await repository.lire()).fiches.firstWhere(
      (f) => f.arrets.isNotEmpty,
    );

    await expectLater(
      SupprimerQuart(repository, utilisateur: responsable)(fiche.id),
      refus('des arrêts ou des déclarations'),
    );
  });

  test('un OF utilisé par une déclaration est refusé', () async {
    await expectLater(
      SupprimerOrdre(repository, utilisateur: responsable)(1),
      refus('des déclarations'),
    );
  });
}
