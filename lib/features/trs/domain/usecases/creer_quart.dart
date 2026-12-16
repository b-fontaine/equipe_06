// Cas d'usage : créer un quart sur un poste. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/campagne.dart';
import '../entities/quart.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class CreerQuart {
  CreerQuart(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(Campagne campagne, int posteId, Quart quart) async {
    gardeResponsable.verifier(_utilisateur);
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
