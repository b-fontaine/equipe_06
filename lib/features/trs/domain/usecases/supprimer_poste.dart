// Cas d'usage (S1) : supprimer un poste sans quart. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class SupprimerPoste {
  SupprimerPoste(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(int posteId) async {
    gardeResponsable.verifier(_utilisateur);
    final campagne = await _repository.lire();
    if (campagne.fiches.any((f) => f.posteId == posteId)) {
      throw const SaisieRefusee(
        'Ce poste a des quarts : supprimez-les d’abord.',
      );
    }
    // Sans aucun poste, la base serait prise pour une base neuve et le jeu fictif rechargé.
    if (campagne.postes.length <= 1) {
      throw const SaisieRefusee('La ligne doit garder au moins un poste.');
    }
    await _repository.supprimerPoste(posteId);
  }
}
