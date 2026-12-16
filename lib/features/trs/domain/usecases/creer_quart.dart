// Cas d'usage : créer un quart sur un poste.
import '../entities/campagne.dart';
import '../entities/quart.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';

class CreerQuart {
  CreerQuart(this._repository);

  final CampagneRepository _repository;

  Future<void> call(Campagne campagne, int posteId, Quart quart) async {
    if (!quart.finUtc.isAfter(quart.debutUtc)) {
      throw const SaisieRefusee('La fin du quart doit être après son début.');
    }
    final chevauche = campagne.fiches.any(
      (f) =>
          f.posteId == posteId &&
          f.quart.debutUtc.isBefore(quart.finUtc) &&
          f.quart.finUtc.isAfter(quart.debutUtc),
    );
    if (chevauche) {
      throw const SaisieRefusee(
        'Ce poste a déjà un quart sur cette période : choisissez un autre jour.',
      );
    }
    await _repository.creerQuart(posteId, quart);
  }
}
