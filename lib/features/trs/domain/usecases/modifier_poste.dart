// Cas d'usage (S1) : renommer un poste et changer sa machine. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class ModifierPoste {
  ModifierPoste(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(
    int posteId, {
    required String nom,
    required String machine,
  }) async {
    gardeResponsable.verifier(_utilisateur);
    if (nom.trim().isEmpty) {
      throw const SaisieRefusee('Le nom du poste est obligatoire.');
    }
    await _repository.modifierPoste(
      posteId,
      nom: nom.trim(),
      machine: machine.trim(),
    );
  }
}
