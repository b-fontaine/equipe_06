// S1 : les actions de gestion du cubit de campagne, sur la vraie base en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/trs/presentation/campagne_cubit.dart';
import 'package:projet_fil_rouge/features/trs/presentation/campagne_state.dart';

void main() {
  late CampagneCubit cubit;

  setUp(() async {
    await sl.reset();
    configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
    // Le responsable gère les données (S1, S2) : l'utilisateur simulé porte ce rôle.
    sl<UtilisateurCourantSimule>().role = Role.responsable;
    cubit = sl<CampagneCubit>();
    await cubit.charger();
  });
  tearDown(() async {
    await sl.reset();
  });

  CampagnePret pret() => cubit.state as CampagnePret;

  test('créer un poste l’ajoute à la campagne, sans motif de refus', () async {
    final motif = await cubit.creerPoste(
      code: 'P8',
      nom: 'Contrôle final',
      machine: 'Station de test',
    );

    expect(motif, isNull);
    expect(pret().campagne.postes.map((p) => p.code), contains('P8'));
  });

  test(
    'renommer un poste change son nom ; un nom vide est refusé avec un motif',
    () async {
      final id = pret().campagne.postes.first.id;

      expect(
        await cubit.modifierPoste(id, nom: 'Nouveau nom', machine: ''),
        isNull,
      );
      expect(
        pret().campagne.postes.singleWhere((p) => p.id == id).nom,
        'Nouveau nom',
      );

      expect(await cubit.modifierPoste(id, nom: '  ', machine: ''), isNotNull);
    },
  );

  test(
    'supprimer un poste qui a des quarts est refusé, et le poste reste affiché',
    () async {
      final id = pret().campagne.postes.first.id;

      final motif = await cubit.supprimerPoste(id);

      expect(motif, isNotNull);
      expect(pret().campagne.postes.any((p) => p.id == id), isTrue);
    },
  );

  test('supprimer un quart qui a des arrêts est refusé', () async {
    final fiche = pret().campagne.fiches.firstWhere((f) => f.arrets.isNotEmpty);

    expect(await cubit.supprimerQuart(fiche.id), isNotNull);
    expect(pret().campagne.fiches.any((f) => f.id == fiche.id), isTrue);
  });

  test('modifier un OF le met à jour ; un cycle nul est refusé', () async {
    final ordre = pret().campagne.ordres.first;

    expect(
      await cubit.modifierOrdre(
        ordre.id,
        produit: 'CT-20',
        quantiteLancee: 700,
        tempsCycleIdealS: 40,
      ),
      isNull,
    );
    final modifie = pret().campagne.ordres.singleWhere((o) => o.id == ordre.id);
    expect((modifie.produit, modifie.tempsCycleIdealS), ('CT-20', 40));

    expect(
      await cubit.modifierOrdre(
        ordre.id,
        produit: 'CT-20',
        quantiteLancee: 700,
        tempsCycleIdealS: 0,
      ),
      isNotNull,
    );
  });

  test('supprimer une déclaration la retire du quart', () async {
    final fiche = pret().campagne.fiches.firstWhere(
      (f) => f.declarations.isNotEmpty,
    );
    final declaration = fiche.declarations.first;

    expect(
      await cubit.supprimerDeclaration(fiche.id, declaration.ordreId!),
      isNull,
    );
    final apres = pret().campagne.fiches.singleWhere((f) => f.id == fiche.id);
    expect(
      apres.declarations.any((d) => d.ordreId == declaration.ordreId),
      isFalse,
    );
  });

  test('la démonstration compte environ 3 000 déclarations et arrêts (S4)', () {
    final campagne = pret().campagne;
    final declarations = campagne.fiches.fold<int>(
      0,
      (n, f) => n + f.declarations.length,
    );
    final arrets = campagne.fiches.fold<int>(0, (n, f) => n + f.arrets.length);

    expect(declarations + arrets, closeTo(3000, 600));
  });
}
