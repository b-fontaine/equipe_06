// Cas d'usage : supprimer un arrêt saisi par erreur. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class SupprimerArret {
  SupprimerArret(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(int arretId) async {
    gardeResponsable.verifier(_utilisateur);
    await _repository.supprimerArret(arretId);
  }
}
