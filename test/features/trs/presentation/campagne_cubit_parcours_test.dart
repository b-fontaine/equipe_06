// Le cubit de campagne : navigation (jour, poste, quart) et actions non couvertes ailleurs,
// sur la vraie base en mémoire, comme gestion_campagne_cubit_test.dart.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/declaration.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/importer_declarations.dart';
import 'package:projet_fil_rouge/features/trs/presentation/campagne_cubit.dart';
import 'package:projet_fil_rouge/features/trs/presentation/campagne_state.dart';

void main() {
  late CampagneCubit cubit;

  setUp(() async {
    await sl.reset();
    configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
    sl<UtilisateurCourantSimule>().role = Role.responsable;
    cubit = sl<CampagneCubit>();
    await cubit.charger();
  });
  tearDown(() async {
    await sl.reset();
  });

  CampagnePret pret() => cubit.state as CampagnePret;

  // Un jour sans quart dans la démonstration (octobre) : 06:00 à 14:00 à Paris, en novembre.
  final quartLibre = Quart(
    debutUtc: DateTime.utc(2026, 11, 2, 5),
    finUtc: DateTime.utc(2026, 11, 2, 13),
  );

  test('choisir un jour, un poste ou un quart change ce qui est affiché', () {
    final postes = pret().campagne.postes;
    final debut = pret().campagne.fiches.first.quart.debutUtc;

    cubit.choisirJour(DateTime.utc(2026, 10, 7));
    expect(pret().jour, DateTime.utc(2026, 10, 7));

    cubit.choisirPoste(postes.last.id);
    expect(pret().posteId, postes.last.id);

    cubit.choisirQuart(debut);
    expect(pret().debutUtc, debut);
  });

  test(
    'avant le chargement, la navigation ne fait rien et une saisie est refusée',
    () async {
      final neuf = sl<CampagneCubit>();

      neuf.choisirPoste(1);
      expect(neuf.state, isA<CampagneChargement>());
      expect(
        await neuf.creerPoste(code: 'P9', nom: 'Essai', machine: 'Banc'),
        'La campagne n’est pas encore chargée.',
      );
      await neuf.close();
    },
  );

  test('créer un quart sur un jour libre l’affiche ; un quart qui chevauche est refusé', () async {
    final posteId = pret().campagne.postes.first.id;

    expect(await cubit.creerQuart(posteId, quartLibre), isNull);
    expect(pret().jour, DateTime.utc(2026, 11, 2));
    expect(pret().debutUtc, quartLibre.debutUtc);

    expect(
      await cubit.creerQuart(posteId, quartLibre),
      contains('déjà un quart'),
    );
  });

  test(
    'supprimer le poste affiché bascule sur le premier poste restant',
    () async {
      final premier = pret().campagne.postes.first.id;
      await cubit.creerPoste(code: 'P9', nom: 'Essai', machine: 'Banc');
      final nouveau = pret().campagne.postes
          .singleWhere((p) => p.code == 'P9')
          .id;
      cubit.choisirPoste(nouveau);

      expect(await cubit.supprimerPoste(nouveau), isNull);
      expect(pret().campagne.postes.any((p) => p.id == nouveau), isFalse);
      expect(pret().posteId, premier);
    },
  );

  test('créer un OF l’ajoute ; un OF sans déclaration se supprime', () async {
    expect(
      await cubit.creerOrdre(
        numero: 'OF-ESSAI',
        produit: 'CT-12',
        quantiteLancee: 100,
        tempsCycleIdealS: 30,
      ),
      isNull,
    );
    final ordre = pret().campagne.ordres.singleWhere(
      (o) => o.numero == 'OF-ESSAI',
    );

    expect(await cubit.supprimerOrdre(ordre.id), isNull);
    expect(pret().campagne.ordres.any((o) => o.id == ordre.id), isFalse);
  });

  test('supprimer un arrêt le retire du quart', () async {
    final fiche = pret().campagne.fiches.firstWhere((f) => f.arrets.isNotEmpty);
    final arret = fiche.arrets.first;

    expect(await cubit.supprimerArret(arret.id!), isNull);
    final apres = pret().campagne.fiches.singleWhere((f) => f.id == fiche.id);
    expect(apres.arrets.any((a) => a.id == arret.id), isFalse);
  });

  test('déclarer un OF pas encore déclaré sur le quart est enregistré ; des rebuts '
      'supérieurs à la production sont refusés', () async {
    final fiche = pret().campagne.fiches.first;
    final ordre = pret().campagne.ordres.firstWhere(
      (o) => !fiche.declarations.any((d) => d.ordreId == o.id),
    );

    expect(
      await cubit.enregistrerDeclaration(
        fiche,
        Declaration(
          piecesProduites: 10,
          piecesRebutees: 1,
          tempsCycleIdealS: ordre.tempsCycleIdealS,
          ordreId: ordre.id,
        ),
      ),
      isNull,
    );
    final apres = pret().campagne.fiches.singleWhere((f) => f.id == fiche.id);
    expect(apres.declarations.any((d) => d.ordreId == ordre.id), isTrue);

    expect(
      await cubit.enregistrerDeclaration(
        apres,
        Declaration(
          piecesProduites: 1,
          piecesRebutees: 5,
          tempsCycleIdealS: ordre.tempsCycleIdealS,
          ordreId: ordre.id,
        ),
      ),
      isNotNull,
    );
  });

  test('un fichier sans les colonnes attendues est refusé en entier', () async {
    final resultat = await cubit.importer('poste;quart\nP1;2026-10-06');

    expect(resultat.rapport, isNull);
    expect(resultat.motif, startsWith('colonnes_manquantes'));
  });

  test('une ligne au poste inconnu est rejetée avec son motif', () async {
    const csv =
        'poste;quart_debut_utc;numero_of;pieces_produites;pieces_rebutees\n'
        'ZZ;2026-10-06T05:00:00Z;OF-INCONNU;10;1\n';

    final resultat = await cubit.importer(csv);

    expect(resultat.motif, isNull);
    expect(resultat.rapport!.importees, 0);
    expect(resultat.rapport!.rejets.single, (
      ligne: 2,
      motif: MotifRejet.posteInconnu,
    ));
  });
}
