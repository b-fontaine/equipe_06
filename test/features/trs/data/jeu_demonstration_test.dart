// Test du jeu de démonstration : volumes, quart de nuit, bornes et reproductibilité (graine fixe).
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/trs/data/jeu_demonstration.dart';

void main() {
  // Le test de reproductibilité ouvre deux bases en mémoire : pas d'avertissement.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late BaseDeDonnees base;

  setUp(() async {
    base = BaseDeDonnees(NativeDatabase.memory());
    await chargerJeuDemonstration(base);
  });
  tearDown(() => base.close());

  test('6 postes, 90 quarts par poste', () async {
    final postes = await base.select(base.postes).get();
    expect(postes, hasLength(6));

    for (final poste in postes) {
      final quarts = await (base.select(
        base.quarts,
      )..where((q) => q.poste.equals(poste.id))).get();
      expect(quarts, hasLength(90), reason: poste.code);
    }
  });

  test(
    'les 6 postes et leurs noms viennent de docs/usine_fictive.md',
    () async {
      final postes = await (base.select(
        base.postes,
      )..orderBy([(p) => OrderingTerm.asc(p.id)])).get();

      expect(postes.map((p) => p.nom), [
        'Approvisionnement',
        'Brasage',
        'Contrôle visuel',
        'Vissage',
        'Étalonnage et test',
        'Conditionnement',
      ]);
      expect(postes.every((p) => p.ligne == 4), isTrue);
    },
  );

  test('3 modèles CT-12, CT-15, CT-20 avec le goulot de la ligne', () async {
    final ofs = await (base.select(
      base.ordresFabrication,
    )..orderBy([(o) => OrderingTerm.asc(o.id)])).get();

    expect(ofs.map((o) => o.produit), [
      'Capteur CT-12',
      'Capteur CT-15',
      'Capteur CT-20',
    ]);
    expect(ofs.map((o) => o.tempsCycleIdealS), [25, 32, 40]);
  });

  test('pas plus de pièces que la capacité du quart', () async {
    final lignes = await (base.select(base.declarationsProduction)).join([
      innerJoin(
        base.ordresFabrication,
        base.ordresFabrication.id.equalsExp(
          base.declarationsProduction.ordreFabrication,
        ),
      ),
      innerJoin(
        base.quarts,
        base.quarts.id.equalsExp(base.declarationsProduction.quart),
      ),
    ]).get();

    for (final ligne in lignes) {
      final quart = ligne.readTable(base.quarts);
      final of = ligne.readTable(base.ordresFabrication);
      final capacite =
          quart.finUtc.difference(quart.debutUtc).inSeconds ~/
          of.tempsCycleIdealS;
      expect(
        ligne.readTable(base.declarationsProduction).piecesProduites <=
            capacite,
        isTrue,
        reason: 'quart ${quart.id}',
      );
    }
  });

  test('une machine par poste, avec les noms du dossier', () async {
    final machines = await (base.select(
      base.machines,
    )..orderBy([(m) => OrderingTerm.asc(m.id)])).get();

    expect(machines.map((m) => m.nom), [
      'Magasin robotisé',
      'Îlot de brasage sélectif',
      'Station de vision',
      'Cobot de vissage',
      'Banc d\'étalonnage automatique',
      'Étiqueteuse et conditionneuse automatique',
    ]);
  });

  test(
    'temps de cycle par machine et par modèle, comme dans le dossier',
    () async {
      final modeles = {
        for (final m in await base.select(base.modeles).get()) m.id: m.code,
      };
      final temps = await (base.select(
        base.tempsCycleMachines,
      )..orderBy([(t) => OrderingTerm.asc(t.machine)])).get();

      final parModele = <String, List<int>>{};
      for (final t in temps) {
        parModele.putIfAbsent(modeles[t.modele]!, () => []).add(t.tempsCycleS);
      }

      expect(parModele['CT-12'], [6, 22, 8, 14, 25, 10]);
      expect(parModele['CT-15'], [7, 26, 8, 14, 32, 10]);
      expect(parModele['CT-20'], [8, 30, 9, 15, 40, 10]);
    },
  );

  test('8 composants par modèle, soit 24 lignes', () async {
    final composants = await base.select(base.composantsModele).get();

    expect(composants, hasLength(24));
  });

  test('environ 3 000 déclarations et arrêts', () async {
    final declarations = await base.select(base.declarationsProduction).get();
    final arrets = await base.select(base.arrets).get();

    expect(declarations.length + arrets.length, inInclusiveRange(2800, 3200));
  });

  test('le quart de nuit du 24 au 25 octobre 2026 dure 540 minutes', () async {
    final nuit = await (base.select(
      base.quarts,
    )..where((q) => q.debutUtc.equals(DateTime.utc(2026, 10, 24, 20)))).get();

    expect(nuit, isNotEmpty);
    expect(
      nuit.first.finUtc.difference(nuit.first.debutUtc),
      const Duration(minutes: 540),
    );
  });

  test('chaque arrêt est dans son quart', () async {
    final quarts = {
      for (final q in await base.select(base.quarts).get()) q.id: q,
    };
    final arrets = await base.select(base.arrets).get();

    for (final arret in arrets) {
      final quart = quarts[arret.quart]!;
      expect(
        arret.debutUtc.isBefore(quart.debutUtc),
        isFalse,
        reason: 'arrêt ${arret.id}',
      );
      expect(
        arret.finUtc.isAfter(quart.finUtc),
        isFalse,
        reason: 'arrêt ${arret.id}',
      );
    }
  });

  test('une même graine produit exactement le même jeu', () async {
    final autre = BaseDeDonnees(NativeDatabase.memory());
    addTearDown(autre.close);
    await chargerJeuDemonstration(autre);

    final arrets = await base.select(base.arrets).get();
    final arretsAutre = await autre.select(autre.arrets).get();

    expect(
      arretsAutre.map((a) => (a.quart, a.debutUtc, a.categorie)).toList(),
      arrets.map((a) => (a.quart, a.debutUtc, a.categorie)).toList(),
    );
  });
}
