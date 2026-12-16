// Cas d'usage : effacer toutes les saisies et revenir au jeu de démonstration. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class ReinitialiserDonnees {
  ReinitialiserDonnees(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call() async {
    gardeResponsable.verifier(_utilisateur);
    await _repository.reinitialiser();
  }
}
