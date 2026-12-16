// Cas d'usage (S1) : supprimer un poste sans quart. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class SupprimerPoste {
  SupprimerPoste(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(int posteId) async {
    gardeResponsable.verifier(_utilisateur);
    await _repository.supprimerPoste(posteId);
  }
}
