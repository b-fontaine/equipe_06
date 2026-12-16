// Cas d'usage (S1) : créer un poste avec sa machine. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class CreerPoste {
  CreerPoste(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<int> call({
    required String code,
    required String nom,
    required String machine,
  }) async {
    gardeResponsable.verifier(_utilisateur);
    if (code.trim().isEmpty || nom.trim().isEmpty) {
      throw const SaisieRefusee(
        'Le code et le nom du poste sont obligatoires.',
      );
    }
    final campagne = await _repository.lire();
    if (campagne.postes.any((p) => p.code == code.trim())) {
      throw SaisieRefusee('Le poste ${code.trim()} existe déjà.');
    }
    return _repository.creerPoste(
      code: code.trim(),
      nom: nom.trim(),
      machine: machine.trim(),
    );
  }
}
