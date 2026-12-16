// Implémentation du contrat CampagneRepository avec la base drift.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/declaration.dart';
import '../domain/entities/quart.dart';
import '../domain/repositories/campagne_repository.dart';
import 'jeu_demonstration.dart';
import 'table_arrets.dart';

class CampagneRepositoryDrift implements CampagneRepository {
  CampagneRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<Campagne> lire() => _base.transaction(() async {
    if (await _base.postes.count().getSingle() == 0) {
      await chargerJeuDemonstration(_base);
    }
    final postes = await _base.select(_base.postes).get();
    final machines = {
      for (final m in await _base.select(_base.machines).get()) m.poste: m.nom,
    };
    final ordres = await _base.select(_base.ordresFabrication).get();
    final quarts =
        await (_base.select(_base.quarts)..orderBy([
              (t) => OrderingTerm.asc(t.debutUtc),
              (t) => OrderingTerm.asc(t.poste),
            ]))
            .get();
    final arrets = await (_base.select(
      _base.arrets,
    )..orderBy([(t) => OrderingTerm.asc(t.debutUtc)])).get();
    final declarations = await _base.select(_base.declarationsProduction).get();

    final cycles = {for (final o in ordres) o.id: o.tempsCycleIdealS};
    final arretsParQuart = <int, List<Arret>>{};
    for (final a in arrets) {
      (arretsParQuart[a.quart] ??= []).add(
        Arret(
          id: a.id,
          categorie:
              CategorieArret.values[categoriesArret.indexOf(a.categorie)],
          debutUtc: a.debutUtc.toUtc(),
          finUtc: a.finUtc.toUtc(),
          commentaire: a.commentaire ?? '',
          ticketGmao: a.ticketGmao,
        ),
      );
    }
    final declarationsParQuart = <int, List<Declaration>>{};
    for (final d in declarations) {
      (declarationsParQuart[d.quart] ??= []).add(
        Declaration(
          piecesProduites: d.piecesProduites,
          piecesRebutees: d.piecesRebutees,
          tempsCycleIdealS: cycles[d.ordreFabrication]!,
          ordreId: d.ordreFabrication,
        ),
      );
    }
    return Campagne(
      postes: [
        for (final p in postes)
          Poste(
            id: p.id,
            code: p.code,
            nom: p.nom,
            machine: machines[p.id] ?? '',
          ),
      ],
      ordres: [
        for (final o in ordres)
          OrdreFabrication(
            id: o.id,
            numero: o.numeroOf,
            produit: o.produit,
            quantiteLancee: o.quantiteLancee,
            tempsCycleIdealS: o.tempsCycleIdealS,
          ),
      ],
      fiches: [
        for (final q in quarts)
          FicheQuart(
            id: q.id,
            posteId: q.poste,
            quart: Quart(
              debutUtc: q.debutUtc.toUtc(),
              finUtc: q.finUtc.toUtc(),
            ),
            arrets: arretsParQuart[q.id] ?? const [],
            declarations: declarationsParQuart[q.id] ?? const [],
          ),
      ],
    );
  });

  @override
  Future<void> creerQuart(int posteId, Quart quart) => _base
      .into(_base.quarts)
      .insert(
        QuartsCompanion.insert(
          poste: posteId,
          debutUtc: quart.debutUtc,
          finUtc: quart.finUtc,
        ),
      );

  @override
  Future<void> creerOrdre({
    required String numero,
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  }) => _base
      .into(_base.ordresFabrication)
      .insert(
        OrdresFabricationCompanion.insert(
          numeroOf: numero,
          produit: produit,
          quantiteLancee: quantiteLancee,
          tempsCycleIdealS: tempsCycleIdealS,
        ),
      );

  @override
  Future<void> enregistrerArret(int quartId, Arret arret) => _base
      .into(_base.arrets)
      .insertOnConflictUpdate(ligneArret(quartId, arret));

  @override
  Future<void> supprimerArret(int arretId) =>
      (_base.delete(_base.arrets)..where((t) => t.id.equals(arretId))).go();

  @override
  Future<void> enregistrerDeclarations(List<DeclarationDeQuart> lignes) =>
      _base.batch((lot) {
        for (final (:quartId, :declaration) in lignes) {
          final ligne = ligneDeclaration(quartId, declaration);
          lot.insert(
            _base.declarationsProduction,
            ligne,
            onConflict: DoUpdate(
              (_) => ligne,
              target: [
                _base.declarationsProduction.quart,
                _base.declarationsProduction.ordreFabrication,
              ],
            ),
          );
        }
      });
}
