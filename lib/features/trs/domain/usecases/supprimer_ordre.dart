// Cas d'usage (S1) : supprimer un OF non utilisé par une déclaration. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class SupprimerOrdre {
  SupprimerOrdre(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(int ordreId) async {
    gardeResponsable.verifier(_utilisateur);
    await _repository.supprimerOrdre(ordreId);
  }
}
