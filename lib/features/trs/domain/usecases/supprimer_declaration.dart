// Cas d'usage (S1) : supprimer la déclaration d'un OF sur un quart. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class SupprimerDeclaration {
  SupprimerDeclaration(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(int quartId, int ordreId) async {
    gardeResponsable.verifier(_utilisateur);
    await _repository.supprimerDeclaration(quartId, ordreId);
  }
}
