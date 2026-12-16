// Cas d'usage (S1) : corriger un OF (produit, quantité, temps de cycle). Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class ModifierOrdre {
  ModifierOrdre(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(
    int ordreId, {
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  }) async {
    gardeResponsable.verifier(_utilisateur);
    if (produit.trim().isEmpty) {
      throw const SaisieRefusee('Le produit est obligatoire.');
    }
    if (quantiteLancee <= 0 || tempsCycleIdealS <= 0) {
      throw const SaisieRefusee(
        'La quantité et le temps de cycle doivent être supérieurs à zéro.',
      );
    }
    await _repository.modifierOrdre(
      ordreId,
      produit: produit.trim(),
      quantiteLancee: quantiteLancee,
      tempsCycleIdealS: tempsCycleIdealS,
    );
  }
}
