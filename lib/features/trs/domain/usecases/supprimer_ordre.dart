// Cas d'usage (S1) : supprimer un OF non utilisé par une déclaration. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class SupprimerOrdre {
  SupprimerOrdre(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(int ordreId) async {
    gardeResponsable.verifier(_utilisateur);
    final campagne = await _repository.lire();
    final utilise = campagne.fiches.any(
      (f) => f.declarations.any((d) => d.ordreId == ordreId),
    );
    if (utilise) {
      throw const SaisieRefusee(
        'Cet OF a des déclarations : supprimez-les d’abord.',
      );
    }
    await _repository.supprimerOrdre(ordreId);
  }
}
