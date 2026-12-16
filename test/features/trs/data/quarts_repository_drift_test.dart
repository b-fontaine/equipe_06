// Test du repository drift du quart : lecture d'un quart, de ses arrêts et de ses déclarations.
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/trs/data/quarts_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/disponibilite.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/trs.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late BaseDeDonnees base;

  setUp(() => base = BaseDeDonnees(NativeDatabase.memory()));
  tearDown(() => base.close());

  /// Le quart du trs.feature : 04:00 à 12:00 UTC, pause 06:00-06:30, panne 07:00-08:00.
  Future<int> quartDeReference() async {
    final poste = await base
        .into(base.postes)
        .insertReturning(
          PostesCompanion.insert(code: 'P1', nom: 'Poste 1', ligne: 4),
        );
    final quart = await base
        .into(base.quarts)
        .insertReturning(
          QuartsCompanion.insert(
            poste: poste.id,
            debutUtc: DateTime.utc(2026, 10, 6, 4),
            finUtc: DateTime.utc(2026, 10, 6, 12),
          ),
        );
    await base
        .into(base.arrets)
        .insert(
          ArretsCompanion.insert(
            quart: quart.id,
            debutUtc: DateTime.utc(2026, 10, 6, 6),
            finUtc: DateTime.utc(2026, 10, 6, 6, 30),
            categorie: 'pause',
          ),
        );
    await base
        .into(base.arrets)
        .insert(
          ArretsCompanion.insert(
            quart: quart.id,
            debutUtc: DateTime.utc(2026, 10, 6, 7),
            finUtc: DateTime.utc(2026, 10, 6, 8),
            categorie: 'panne',
          ),
        );
    final of = await base
        .into(base.ordresFabrication)
        .insertReturning(
          OrdresFabricationCompanion.insert(
            numeroOf: 'OF-1',
            produit: 'Capteur CT-12',
            quantiteLancee: 1000,
            tempsCycleIdealS: 25,
          ),
        );
    await base
        .into(base.declarationsProduction)
        .insert(
          DeclarationsProductionCompanion.insert(
            quart: quart.id,
            ordreFabrication: of.id,
            piecesProduites: 800,
            piecesRebutees: 20,
          ),
        );
    return quart.id;
  }

  test('lit le quart, ses arrêts et ses déclarations', () async {
    final id = await quartDeReference();
    final lu = await QuartsRepositoryDrift(base, quartId: id).quartConsulte();

    expect(
      lu.quart,
      Quart(
        id: id,
        debutUtc: DateTime.utc(2026, 10, 6, 4),
        finUtc: DateTime.utc(2026, 10, 6, 12),
      ),
    );
    expect(lu.arrets, [
      Arret(
        categorie: CategorieArret.pause,
        debutUtc: DateTime.utc(2026, 10, 6, 6),
        finUtc: DateTime.utc(2026, 10, 6, 6, 30),
      ),
      Arret(
        categorie: CategorieArret.panne,
        debutUtc: DateTime.utc(2026, 10, 6, 7),
        finUtc: DateTime.utc(2026, 10, 6, 8),
      ),
    ]);
    expect(
      lu.declarations.map(
        (d) => (d.piecesProduites, d.piecesRebutees, d.tempsCycleIdealS),
      ),
      [(800, 20, 25)],
    );
  });

  test('la disponibilité calculée sur le quart lu est 86,7 %', () async {
    final id = await quartDeReference();
    final lu = await QuartsRepositoryDrift(base, quartId: id).quartConsulte();

    expect(disponibiliteEnDixiemes(calculerTemps(lu.quart, lu.arrets)), 867);
  });

  test('un quart sans arrêt ni déclaration se lit sans erreur', () async {
    final poste = await base
        .into(base.postes)
        .insertReturning(
          PostesCompanion.insert(code: 'P2', nom: 'Poste 2', ligne: 4),
        );
    final quart = await base
        .into(base.quarts)
        .insertReturning(
          QuartsCompanion.insert(
            poste: poste.id,
            debutUtc: DateTime.utc(2026, 10, 6, 4),
            finUtc: DateTime.utc(2026, 10, 6, 12),
          ),
        );

    final lu = await QuartsRepositoryDrift(
      base,
      quartId: quart.id,
    ).quartConsulte();

    expect(lu.arrets, isEmpty);
    expect(lu.declarations, isEmpty);
  });
  test(
    'performance, qualité et TRS lus en base : 85,5 %, 97,5 %, 72,2 %',
    () async {
      final id = await quartDeReference();
      final lu = await QuartsRepositoryDrift(base, quartId: id).quartConsulte();

      final trs = calculerTrs(
        calculerTemps(lu.quart, lu.arrets),
        lu.declarations,
      );

      expect(trs.performance, 855);
      expect(trs.qualite, 975);
      expect(trs.trs, 722);
    },
  );
}
