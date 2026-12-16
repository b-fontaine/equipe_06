// Implémentation du contrat CampagneRepository avec la base drift.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/declaration.dart';
import '../domain/entities/quart.dart';
import '../domain/repositories/campagne_repository.dart';
import 'campagne_fictive.dart';

class CampagneRepositoryDrift implements CampagneRepository {
  CampagneRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<Campagne> lire() => _base.transaction(() async {
    final postes = await _base.select(_base.postes).get();
    if (postes.isEmpty) {
      final campagne = campagneFictive();
      await _remplir(campagne);
      return campagne;
    }
    final ordres = await _base.select(_base.ordresFabrication).get();
    final quarts =
        await (_base.select(_base.quarts)..orderBy([
              (t) => OrderingTerm.asc(t.debutUtc),
              (t) => OrderingTerm.asc(t.posteId),
            ]))
            .get();
    final arrets = await (_base.select(
      _base.arrets,
    )..orderBy([(t) => OrderingTerm.asc(t.debutUtc)])).get();
    final declarations = await _base.select(_base.declarationsProduction).get();

    final cycles = {for (final o in ordres) o.id: o.tempsCycleIdealS};
    final arretsParQuart = <int, List<Arret>>{};
    for (final a in arrets) {
      (arretsParQuart[a.quartId] ??= []).add(
        Arret(
          id: a.id,
          categorie: a.categorie,
          debutUtc: a.debutUtc.toUtc(),
          finUtc: a.finUtc.toUtc(),
          commentaire: a.commentaire,
          ticketGmao: a.ticketGmao,
        ),
      );
    }
    final declarationsParQuart = <int, List<Declaration>>{};
    for (final d in declarations) {
      (declarationsParQuart[d.quartId] ??= []).add(
        Declaration(
          piecesProduites: d.piecesProduites,
          piecesRebutees: d.piecesRebutees,
          tempsCycleIdealS: cycles[d.ordreId]!,
          ordreId: d.ordreId,
        ),
      );
    }
    return Campagne(
      postes: [
        for (final p in postes)
          Poste(id: p.id, code: p.code, nom: p.nom, machine: p.machine),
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
            posteId: q.posteId,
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

  Future<void> _remplir(Campagne c) => _base.batch((lot) {
    lot.insertAll(_base.postes, [
      for (final p in c.postes)
        PostesCompanion.insert(
          id: Value(p.id),
          code: p.code,
          nom: p.nom,
          machine: p.machine,
          ligne: 4,
        ),
    ]);
    lot.insertAll(_base.ordresFabrication, [
      for (final o in c.ordres)
        OrdresFabricationCompanion.insert(
          id: Value(o.id),
          numeroOf: o.numero,
          produit: o.produit,
          quantiteLancee: o.quantiteLancee,
          tempsCycleIdealS: o.tempsCycleIdealS,
        ),
    ]);
    lot.insertAll(_base.quarts, [
      for (final f in c.fiches)
        QuartsCompanion.insert(
          id: Value(f.id),
          posteId: f.posteId,
          debutUtc: f.quart.debutUtc,
          finUtc: f.quart.finUtc,
        ),
    ]);
    lot.insertAll(_base.arrets, [
      for (final f in c.fiches)
        for (final a in f.arrets) _ligneArret(f.id, a),
    ]);
    lot.insertAll(_base.declarationsProduction, [
      for (final f in c.fiches)
        for (final d in f.declarations) _ligneDeclaration(f.id, d),
    ]);
  });

  @override
  Future<void> creerQuart(int posteId, Quart quart) => _base
      .into(_base.quarts)
      .insert(
        QuartsCompanion.insert(
          posteId: posteId,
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
      .insertOnConflictUpdate(_ligneArret(quartId, arret));

  @override
  Future<void> supprimerArret(int arretId) =>
      (_base.delete(_base.arrets)..where((t) => t.id.equals(arretId))).go();

  @override
  Future<void> enregistrerDeclarations(List<DeclarationDeQuart> lignes) =>
      _base.batch((lot) {
        for (final (:quartId, :declaration) in lignes) {
          final ligne = _ligneDeclaration(quartId, declaration);
          lot.insert(
            _base.declarationsProduction,
            ligne,
            onConflict: DoUpdate(
              (_) => ligne,
              target: [
                _base.declarationsProduction.quartId,
                _base.declarationsProduction.ordreId,
              ],
            ),
          );
        }
      });

  ArretsCompanion _ligneArret(int quartId, Arret a) => ArretsCompanion.insert(
    id: Value.absentIfNull(a.id),
    quartId: quartId,
    debutUtc: a.debutUtc.toUtc(),
    finUtc: a.finUtc.toUtc(),
    categorie: a.categorie,
    commentaire: Value(a.commentaire),
    ticketGmao: Value(a.ticketGmao),
  );

  DeclarationsProductionCompanion _ligneDeclaration(
    int quartId,
    Declaration d,
  ) => DeclarationsProductionCompanion.insert(
    quartId: quartId,
    ordreId: d.ordreId!,
    piecesProduites: d.piecesProduites,
    piecesRebutees: d.piecesRebutees,
  );
}
