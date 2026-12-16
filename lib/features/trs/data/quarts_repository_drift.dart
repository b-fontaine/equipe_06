// Implémentation du contrat QuartsRepository avec la base drift : lit un quart et ses arrêts.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/declaration.dart';
import '../domain/entities/quart.dart';
import '../domain/repositories/quarts_repository.dart';

/// Les catégories de la base (snake_case) vers celles du domaine.
const _categories = {
  'pause': CategorieArret.pause,
  'maintenance_preventive': CategorieArret.maintenancePreventive,
  'etalonnage': CategorieArret.etalonnage,
  'panne': CategorieArret.panne,
  'changement_serie': CategorieArret.changementSerie,
  'attente_matiere': CategorieArret.attenteMatiere,
  'micro_arret': CategorieArret.microArret,
};

class QuartsRepositoryDrift implements QuartsRepository {
  QuartsRepositoryDrift(this._base, {required this._quartId});

  final BaseDeDonnees _base;

  /// Le quart choisi (poste et quart), lu en base.
  final int _quartId;

  @override
  Future<QuartObserve> quartConsulte() async {
    final ligne = await (_base.select(
      _base.quarts,
    )..where((q) => q.id.equals(_quartId))).getSingleOrNull();
    if (ligne == null) throw Exception('Quart $_quartId introuvable.');

    final arrets =
        await (_base.select(_base.arrets)
              ..where((a) => a.quart.equals(_quartId))
              ..orderBy([(a) => OrderingTerm.asc(a.debutUtc)]))
            .get();

    final lignesDeclaration =
        await (_base.select(_base.declarationsProduction).join([
          innerJoin(
            _base.ordresFabrication,
            _base.ordresFabrication.id.equalsExp(
              _base.declarationsProduction.ordreFabrication,
            ),
          ),
        ])..where(_base.declarationsProduction.quart.equals(_quartId))).get();

    return (
      quart: Quart(
        id: ligne.id,
        debutUtc: ligne.debutUtc.toUtc(),
        finUtc: ligne.finUtc.toUtc(),
      ),
      arrets: [
        for (final a in arrets)
          Arret(
            categorie: _categories[a.categorie]!,
            debutUtc: a.debutUtc.toUtc(),
            finUtc: a.finUtc.toUtc(),
          ),
      ],
      declarations: [
        for (final r in lignesDeclaration)
          Declaration(
            piecesProduites: r
                .readTable(_base.declarationsProduction)
                .piecesProduites,
            piecesRebutees: r
                .readTable(_base.declarationsProduction)
                .piecesRebutees,
            tempsCycleIdealS: r
                .readTable(_base.ordresFabrication)
                .tempsCycleIdealS,
          ),
      ],
    );
  }
}
