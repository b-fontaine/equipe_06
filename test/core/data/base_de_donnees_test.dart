// Test d'intégrité de la base sur une base SQLite en mémoire : schéma, clés étrangères, contraintes.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';

void main() {
  late BaseDeDonnees base;

  setUp(() => base = BaseDeDonnees(NativeDatabase.memory()));
  tearDown(() => base.close());

  test('chaque table déclarée existe dans la base créée', () async {
    final lignes = await base
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();

    expect(
      lignes.map((l) => l.read<String>('name')),
      unorderedEquals(base.allTables.map((t) => t.actualTableName)),
    );
  });

  test('les clés étrangères sont activées', () async {
    final ligne = await base.customSelect('PRAGMA foreign_keys').getSingle();
    expect(ligne.read<int>('foreign_keys'), 1);
  });

  test('SQLite ne signale aucun défaut d’intégrité', () async {
    final integrite = await base
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    final cles = await base.customSelect('PRAGMA foreign_key_check').get();

    expect(integrite.read<String>('integrity_check'), 'ok');
    expect(cles, isEmpty);
  });

  test('la table jets a les colonnes attendues, en ASCII snake_case', () async {
    final colonnes = await base.customSelect('PRAGMA table_info(jets)').get();

    expect(colonnes.map((c) => c.read<String>('name')), [
      'id',
      'valeur',
      'dd',
      'reussi',
      'lance_le',
    ]);
  });

  test('la base refuse un jet de valeur 0', () async {
    final insertion = base
        .into(base.jets)
        .insert(
          JetsCompanion.insert(
            valeur: 0,
            dd: 10,
            reussi: false,
            lanceLe: DateTime.utc(2026, 12, 2),
          ),
        );

    await expectLater(insertion, throwsA(isA<SqliteException>()));
  });

  group('tables du thème B', () {
    Future<List<String>> colonnes(String table) async {
      final lignes = await base.customSelect('PRAGMA table_info($table)').get();
      return lignes.map((c) => c.read<String>('name')).toList();
    }

    final debut = DateTime.utc(2026, 10, 6, 4);
    final fin = DateTime.utc(2026, 10, 6, 12);

    Future<int> unPoste() => base
        .into(base.postes)
        .insert(PostesCompanion.insert(code: 'P1', nom: 'Vissage', ligne: 4));

    Future<int> unQuart(int poste) => base
        .into(base.quarts)
        .insert(
          QuartsCompanion.insert(poste: poste, debutUtc: debut, finUtc: fin),
        );

    Future<int> unOf() => base
        .into(base.ordresFabrication)
        .insert(
          OrdresFabricationCompanion.insert(
            numeroOf: 'OF-001',
            produit: 'Carte de commande',
            quantiteLancee: 500,
            tempsCycleIdealS: 30,
          ),
        );

    test('les cinq tables ont les colonnes de l’énoncé', () async {
      expect(await colonnes('poste'), ['id', 'code', 'nom', 'ligne']);
      expect(await colonnes('quart'), ['id', 'poste', 'debut_utc', 'fin_utc']);
      expect(await colonnes('ordre_fabrication'), [
        'id',
        'numero_of',
        'produit',
        'quantite_lancee',
        'temps_cycle_ideal_s',
      ]);
      expect(await colonnes('declaration_production'), [
        'id',
        'quart',
        'ordre_fabrication',
        'pieces_produites',
        'pieces_rebutees',
      ]);
      expect(await colonnes('arret'), [
        'id',
        'quart',
        'debut_utc',
        'fin_utc',
        'categorie',
        'commentaire',
        'ticket_gmao',
      ]);
    });

    test('aucune table ne stocke d’identifiant d’opérateur', () async {
      for (final table in [
        'poste',
        'quart',
        'ordre_fabrication',
        'declaration_production',
        'arret',
      ]) {
        expect(
          (await colonnes(table)).where((c) => c.contains('operateur')),
          isEmpty,
          reason: table,
        );
      }
    });

    test('la base refuse un quart qui finit avant de commencer', () async {
      final poste = await unPoste();
      final insertion = base
          .into(base.quarts)
          .insert(
            QuartsCompanion.insert(poste: poste, debutUtc: fin, finUtc: debut),
          );

      await expectLater(insertion, throwsA(isA<SqliteException>()));
    });

    test('la base refuse un quart sur un poste inexistant', () async {
      await expectLater(unQuart(999), throwsA(isA<SqliteException>()));
    });

    test('la base refuse deux postes de même code', () async {
      await unPoste();
      await expectLater(unPoste(), throwsA(isA<SqliteException>()));
    });

    test('la base refuse un temps de cycle nul', () async {
      final insertion = base
          .into(base.ordresFabrication)
          .insert(
            OrdresFabricationCompanion.insert(
              numeroOf: 'OF-002',
              produit: 'Capteur',
              quantiteLancee: 10,
              tempsCycleIdealS: 0,
            ),
          );

      await expectLater(insertion, throwsA(isA<SqliteException>()));
    });

    test('la base refuse plus de rebuts que de pièces produites', () async {
      final quart = await unQuart(await unPoste());
      final insertion = base
          .into(base.declarationsProduction)
          .insert(
            DeclarationsProductionCompanion.insert(
              quart: quart,
              ordreFabrication: await unOf(),
              piecesProduites: 10,
              piecesRebutees: 11,
            ),
          );

      await expectLater(insertion, throwsA(isA<SqliteException>()));
    });

    test(
      'la base refuse une déclaration en double (même quart, même OF)',
      () async {
        final quart = await unQuart(await unPoste());
        final of = await unOf();
        Future<int> declarer() => base
            .into(base.declarationsProduction)
            .insert(
              DeclarationsProductionCompanion.insert(
                quart: quart,
                ordreFabrication: of,
                piecesProduites: 10,
                piecesRebutees: 0,
              ),
            );

        await declarer();
        await expectLater(declarer(), throwsA(isA<SqliteException>()));
      },
    );

    test('la base refuse une catégorie d’arrêt inconnue', () async {
      final quart = await unQuart(await unPoste());
      final insertion = base
          .into(base.arrets)
          .insert(
            ArretsCompanion.insert(
              quart: quart,
              debutUtc: debut,
              finUtc: fin,
              categorie: 'cafe',
            ),
          );

      await expectLater(insertion, throwsA(isA<SqliteException>()));
    });

    test(
      'la base accepte un arrêt valide, sans commentaire ni ticket',
      () async {
        final quart = await unQuart(await unPoste());
        await base
            .into(base.arrets)
            .insert(
              ArretsCompanion.insert(
                quart: quart,
                debutUtc: debut,
                finUtc: debut.add(const Duration(minutes: 45)),
                categorie: 'panne',
              ),
            );

        expect(await base.select(base.arrets).get(), hasLength(1));
      },
    );
  });
}
