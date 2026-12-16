// Cas d'usage (S1) : supprimer un quart sans arrêt ni déclaration. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class SupprimerQuart {
  SupprimerQuart(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(int quartId) async {
    gardeResponsable.verifier(_utilisateur);
    final campagne = await _repository.lire();
    final occupe = campagne.fiches.any(
      (f) =>
          f.id == quartId && (f.arrets.isNotEmpty || f.declarations.isNotEmpty),
    );
    if (occupe) {
      throw const SaisieRefusee(
        'Ce quart a des arrêts ou des déclarations : supprimez-les d’abord.',
      );
    }
    await _repository.supprimerQuart(quartId);
  }
}
